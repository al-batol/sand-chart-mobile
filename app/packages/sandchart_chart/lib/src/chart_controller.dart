import 'dart:async';
import 'dart:collection';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

import 'package:sandchart_chart/src/candle_data.dart';
import 'package:sandchart_chart/src/engine/price_scale.dart';
import 'package:sandchart_chart/src/engine/series.dart';
import 'package:sandchart_chart/src/engine/viewport.dart';
import 'package:sandchart_chart/src/engine/volume.dart';
import 'package:sandchart_chart/src/format.dart';

/// How the bars are drawn.
enum ChartType { candles, bars, line, area, heikinAshi }

/// Crosshair state: where it is in the widget (logical px, inside the plot),
/// the bar it snaps to (if any) and the price under it, in ticks.
@immutable
class ChartCrosshair {
  const ChartCrosshair({
    required this.position,
    required this.index,
    required this.price,
    this.candle,
  });

  /// Position inside the chart widget; x snaps to the bar centre.
  final Offset position;

  /// Index into [ChartController.candles] of the bar under it, or null past
  /// either end of the data.
  final int? index;

  /// Price under the crosshair in (fractional) ticks.
  final double price;

  /// The bar under it, for a legend; null when [index] is null.
  final CandleData? candle;

  @override
  bool operator ==(Object other) =>
      other is ChartCrosshair &&
      other.position == position &&
      other.index == index &&
      other.price == price &&
      other.candle == candle;

  @override
  int get hashCode => Object.hash(position, index, price, candle);
}

/// Geometry of one frame, shared by every layer. All rects are in the chart
/// widget's logical pixels.
@immutable
class ChartFrame {
  const ChartFrame({
    required this.size,
    required this.plot,
    required this.priceRect,
    required this.volumeRect,
    required this.priceAxis,
    required this.timeAxis,
    required this.scale,
    required this.first,
    required this.last,
    required this.volumeMax,
    required this.viewport,
  });

  final Size size;

  /// Price plot and volume pane together (everything left of the price axis
  /// and above the time axis).
  final Rect plot;

  /// Where prices are drawn: [plot] less a volume pane.
  final Rect priceRect;

  /// Where the volume bars are drawn (over [priceRect] or in its own pane);
  /// null when hidden.
  final Rect? volumeRect;
  final Rect priceAxis;
  final Rect timeAxis;

  /// Maps prices to rows of [priceRect] (0 = its top).
  final PriceScale scale;

  /// Inclusive range of bars on screen; `last < first` when there are none.
  final int first;
  final int last;

  /// Largest volume on screen: the volume scale. 0 when nothing to draw.
  final double volumeMax;
  final Viewport viewport;

  double indexToX(num index) => viewport.indexToX(index.toDouble(), plot.width);
  double xToIndex(double x) => viewport.xToIndex(x, plot.width);

  /// Row in the widget of a price in ticks.
  double priceToY(double price) => priceRect.top + scale.toY(price);
  double yToPrice(double y) => scale.fromY(y - priceRect.top);

  bool get isEmpty => last < first;
}

class _Signal extends ChangeNotifier {
  void fire() => notifyListeners();
}

/// Frame-rate state of a chart: candles, viewport, crosshair and settings.
///
/// Feed it with [setCandles], [prependCandles] and [updateLive]; give it to a
/// `SandchartChart`. It is a [ChangeNotifier]: listeners hear every change
/// (data, viewport, crosshair, settings), for a legend or a toolbar. The
/// widget repaints in layers: [baseLayer] (history bars, axes, grid),
/// [liveLayer] (the forming bar and the last-price line) and [crosshair], so a
/// live tick inside the current price range repaints only the live layer.
///
/// Ported from the state half of upstream `app/ui/src/chart/chart.ts`.
class ChartController extends ChangeNotifier {
  ChartController({
    this._priceScale = 2,
    this._qtyScale = 0,
    this._chartType = ChartType.candles,
    this._volumeMode = VolumeMode.overlay,
    this._scaleMode = PriceScaleMode.linear,
    double barWidth = defaultBarWidth,
  }) : _view = Viewport(barWidth: barWidth, rightIndex: 0);

  static const double defaultBarWidth = 8;

  /// Empty bars between the last candle and the price axis after a reset.
  static const int rightMarginBars = 5;

  /// [onNeedOlder] fires when the left edge is this close to the first bar.
  static const int needOlderBars = 100;

  /// Bars that must stay on screen at either edge while panning.
  static const int keepVisibleBars = 5;

  final Series _series = Series();
  final Series _heikin = Series(0);
  final List<CandleData> _candles = [];
  late final UnmodifiableListView<CandleData> _candlesView =
      UnmodifiableListView(_candles);

  int _priceScale;
  int _qtyScale;
  bool _atHistoryStart = false;
  bool _olderPending = false;

  ChartType _chartType;
  VolumeMode _volumeMode;
  PriceScaleMode _scaleMode;
  Viewport _view;

  /// Manual price range (ticks) after an axis drag; null = autoscale.
  (double, double)? _manualRange;

  Size _size = Size.zero;
  double _priceAxisWidth = 64;
  double _timeAxisHeight = 24;
  double Function(String)? _measure;
  Object? _labelStyleKey;
  final Map<int, double> _labelWidths = {};

  ChartFrame? _frame;
  ChartFrame? _lastBaseFrame;

  final _Signal _baseSignal = _Signal();
  final _Signal _liveSignal = _Signal();
  final ValueNotifier<ChartCrosshair?> _crosshair = ValueNotifier(null);
  Offset? _crosshairPoint;

  /// Called when the view nears the first bar and older candles should be
  /// loaded. Answer with [prependCandles] (also with an empty list at the
  /// start of history) or [releaseOlder] on failure; until then it is not
  /// called again.
  VoidCallback? onNeedOlder;

  // ---- Data -------------------------------------------------------------

  /// Every bar, oldest first; the last one is the live (forming) bar.
  List<CandleData> get candles => _candlesView;

  /// Price decimals of the instrument (ticks per unit = 10^priceScale).
  int get priceScale => _priceScale;

  /// Quantity decimals of the instrument, for volume labels.
  int get qtyScale => _qtyScale;

  bool get atHistoryStart => _atHistoryStart;

  /// The columns the painters read: real candles.
  Series get series => _series;

  /// What the chart type draws: the real candles or Heikin Ashi bars.
  Series get shown => _chartType == ChartType.heikinAshi ? _heikin : _series;

  /// Replaces all bars and resets the view to the latest bar.
  void setCandles(
    List<CandleData> candles, {
    int priceScale = 2,
    int qtyScale = 0,
    bool atHistoryStart = false,
  }) {
    _candles
      ..clear()
      ..addAll(candles);
    _series.assign(candles);
    _priceScale = priceScale;
    _qtyScale = qtyScale;
    _atHistoryStart = atHistoryStart;
    _olderPending = false;
    _rebuildShown(0);
    _resetView();
    _changed(base: true);
  }

  /// Puts older bars in front; the view stays on the same bars. Bars not
  /// older than the current first one are ignored. An empty answer (or
  /// [atHistoryStart]) marks the start of history.
  void prependCandles(List<CandleData> older, {bool atHistoryStart = false}) {
    _olderPending = false;
    if (atHistoryStart) _atHistoryStart = true;
    final firstTime = _candles.isEmpty ? null : _candles.first.time;
    var n = 0;
    while (n < older.length &&
        (firstTime == null || older[n].time < firstTime)) {
      n++;
    }
    if (n == 0) {
      _atHistoryStart = true;
      _changed(base: true);
      return;
    }
    final add = older.sublist(0, n);
    _candles.insertAll(0, add);
    _series.prepend(add);
    _rebuildShown(0);
    _view = _view.copyWith(rightIndex: _view.rightIndex + n);
    _changed(base: true);
  }

  /// Ends an older-page request that failed: [onNeedOlder] may fire again.
  void releaseOlder() {
    _olderPending = false;
    _scheduleNeedOlder();
  }

  /// Applies a live bar: replaces the last bar when it has the same time,
  /// appends it when newer (the view follows when it showed the last bar),
  /// ignores it when older.
  void updateLive(CandleData c) {
    if (_candles.isEmpty) {
      setCandles([c], priceScale: _priceScale, qtyScale: _qtyScale);
      return;
    }
    final lastTime = _candles.last.time;
    if (c.time < lastTime) return;
    if (c.time > lastTime) {
      final following = _view.rightIndex >= _series.count - 1;
      _candles.add(c);
      _series.append(c);
      _rebuildShown(_series.count - 1);
      if (following) _view = _view.copyWith(rightIndex: _view.rightIndex + 1);
      _changed(base: true);
      return;
    }
    final i = _series.count - 1;
    _candles[i] = c;
    _series.setAt(i, c);
    _rebuildShown(i);
    _frame = null;
    final f = frame;
    final b = _lastBaseFrame;
    final rescale =
        b == null ||
        b.scale.min != f.scale.min ||
        b.scale.max != f.scale.max ||
        b.volumeMax != f.volumeMax ||
        b.priceAxis != f.priceAxis ||
        b.first != f.first ||
        b.last != f.last;
    if (rescale) {
      _lastBaseFrame = f;
      _baseSignal.fire();
    }
    _refreshCrosshair();
    _liveSignal.fire();
    notifyListeners();
  }

  /// Removes every bar.
  void clear() =>
      setCandles(const [], priceScale: _priceScale, qtyScale: _qtyScale);

  // ---- Settings ---------------------------------------------------------

  ChartType get chartType => _chartType;
  set chartType(ChartType t) {
    if (t == _chartType) return;
    _chartType = t;
    _rebuildShown(0);
    _changed(base: true);
  }

  VolumeMode get volumeMode => _volumeMode;
  set volumeMode(VolumeMode m) {
    if (m == _volumeMode) return;
    _volumeMode = m;
    _changed(base: true);
  }

  PriceScaleMode get scaleMode => _scaleMode;
  set scaleMode(PriceScaleMode m) {
    if (m == _scaleMode) return;
    _scaleMode = m;
    _manualRange = null;
    _changed(base: true);
  }

  // ---- Viewport ---------------------------------------------------------

  Viewport get viewport => _view;

  /// Whether the last bar is on screen (live updates then keep it there).
  bool get isAtLatest => _view.rightIndex >= _series.count - 1;

  /// Whether the price range follows the visible bars.
  bool get autoScale => _manualRange == null;

  /// Pans by [delta] logical px: x moves through time (right reveals older
  /// bars); y moves the price range only when it is manual.
  void panBy(Offset delta) {
    if (_series.count == 0) return;
    _view = _view.panBy(delta.dx);
    final m = _manualRange;
    if (m != null && delta.dy != 0) {
      final f = frame;
      final h = f.priceRect.height;
      if (h > 0) {
        final top = f.scale.fromY(-delta.dy);
        final bottom = f.scale.fromY(h - delta.dy);
        _manualRange = (bottom, top);
      }
    }
    _changed(base: true);
  }

  /// Zooms time by [factor] around [anchorX] (px from the plot's left edge);
  /// the bar under the anchor stays there.
  void zoomAt(double anchorX, double factor) {
    final w = _plotWidth;
    if (w <= 0 || !factor.isFinite || factor <= 0) return;
    _view = _view.zoomAt(anchorX, w, factor);
    _changed(base: true);
  }

  /// Stretches the price range by [factor] around its centre (> 1 shows a
  /// wider range); turns autoscale off.
  void scalePrice(double factor) {
    if (!factor.isFinite || factor <= 0) return;
    final s = frame.scale;
    final log = _scaleMode == PriceScaleMode.log;
    double fwd(double v) => log ? math.log(math.max(1, v)) : v;
    double inv(double v) => log ? math.exp(v) : v;
    final lo = fwd(s.min);
    final hi = fwd(s.max);
    final mid = (lo + hi) / 2;
    final half = math.max((hi - lo) / 2 * factor, log ? 1e-6 : 1e-3);
    _manualRange = (inv(mid - half), inv(mid + half));
    _changed(base: true);
  }

  /// Turns autoscale back on.
  void resetPriceScale() {
    if (_manualRange == null) return;
    _manualRange = null;
    _changed(base: true);
  }

  /// Back to the latest bar at the default bar width, with autoscale.
  void scrollToLatest() {
    _manualRange = null;
    _resetView();
    _changed(base: true);
  }

  // ---- Crosshair --------------------------------------------------------

  /// The crosshair, repainted on its own layer.
  ValueListenable<ChartCrosshair?> get crosshair => _crosshair;

  /// Shows the crosshair at [position] (widget px); it snaps to a bar.
  void showCrosshair(Offset position) {
    _crosshairPoint = position;
    _refreshCrosshair();
    notifyListeners();
  }

  void hideCrosshair() {
    if (_crosshairPoint == null) return;
    _crosshairPoint = null;
    _crosshair.value = null;
    notifyListeners();
  }

  void _refreshCrosshair() {
    final p = _crosshairPoint;
    if (p == null) return;
    final f = frame;
    final x = p.dx.clamp(f.plot.left, f.plot.right);
    final y = p.dy.clamp(f.plot.top, f.plot.bottom);
    final i = f.xToIndex(x).round();
    final valid = i >= 0 && i < _series.count;
    _crosshair.value = ChartCrosshair(
      position: Offset(valid ? f.indexToX(i) : x, y),
      index: valid ? i : null,
      price: f.yToPrice(y),
      candle: valid ? _candles[i] : null,
    );
  }

  // ---- Layers and layout (used by the widget) ----------------------------

  /// Fires when the history bars, axes or grid must repaint.
  Listenable get baseLayer => _baseSignal;

  /// Fires when the live bar or the last-price line must repaint.
  Listenable get liveLayer => _liveSignal;

  /// Tells the controller the widget's size and axis sizes. Called by the
  /// widget during layout; does not notify (the painters repaint anyway).
  ///
  /// [measureLabel] gives the width of an axis label; with it the price axis
  /// grows past [priceAxisWidth] when the prices need it. Pass a new
  /// [labelStyleKey] whenever the label style or text scale changes.
  void layout(
    Size size, {
    double? priceAxisWidth,
    double? timeAxisHeight,
    double Function(String label)? measureLabel,
    Object? labelStyleKey,
  }) {
    final paw = priceAxisWidth ?? _priceAxisWidth;
    final tah = timeAxisHeight ?? _timeAxisHeight;
    final measureChanged =
        measureLabel != null && labelStyleKey != _labelStyleKey;
    if (measureChanged) {
      _measure = measureLabel;
      _labelStyleKey = labelStyleKey;
      _labelWidths.clear();
    }
    if (size == _size &&
        paw == _priceAxisWidth &&
        tah == _timeAxisHeight &&
        !measureChanged) {
      return;
    }
    final firstLayout = _size.isEmpty;
    _size = size;
    _priceAxisWidth = paw;
    _timeAxisHeight = tah;
    if (firstLayout && _series.count > 0) _resetView();
    _clampView();
    _frame = null;
    _lastBaseFrame = null;
    _scheduleNeedOlder();
  }

  /// Geometry of the current frame (cached until something changes).
  ChartFrame get frame => _frame ??= _computeFrame();

  /// Called by the base painter: the frame it drew, so a live tick can tell
  /// whether the base layer must repaint.
  // ignore: use_setters_to_change_properties, reads as an event, not a property.
  void markBasePainted(ChartFrame f) => _lastBaseFrame = f;

  /// Padding left and right of a price axis label.
  static const double axisLabelPad = 6;

  /// Price axis width: the minimum, or wide enough for the last price's
  /// label (digits measured as `8`, plus one spare digit).
  double get _axisWidth {
    final m = _measure;
    if (m == null || _candles.isEmpty) return _priceAxisWidth;
    final len = formatTicks(_candles.last.close, _priceScale).length;
    final w = _labelWidths.putIfAbsent(len, () => m('8' * (len + 1)));
    return math.max(_priceAxisWidth, (w + 2 * axisLabelPad).ceilToDouble());
  }

  double get _plotWidth => math.max(0, _size.width - _axisWidth);

  ChartFrame _computeFrame() {
    final w = _plotWidth;
    final plotH = math.max(0, _size.height - _timeAxisHeight).toDouble();
    final plot = Rect.fromLTWH(0, 0, w, plotH);
    final paneH = _volumeMode == VolumeMode.pane
        ? volumePaneHeight(plotH)
        : 0.0;
    final priceRect = Rect.fromLTWH(0, 0, w, math.max(0, plotH - paneH));
    final volumeRect = switch (_volumeMode) {
      VolumeMode.hidden => null,
      VolumeMode.pane => Rect.fromLTWH(0, priceRect.bottom, w, paneH),
      VolumeMode.overlay => () {
        final h = overlayVolumeHeight(priceRect.height);
        return Rect.fromLTWH(0, priceRect.bottom - h, w, h);
      }(),
    };
    final (first, last) = _view.visibleRange(w, _series.count);
    final s = shown;
    final range =
        _manualRange ?? autoscale(s.low, s.high, first, last, mode: _scaleMode);
    final scale = PriceScale(range.$1, range.$2, priceRect.height, _scaleMode);
    var vMax = 0.0;
    if (volumeRect != null) {
      for (var i = first; i <= last; i++) {
        if (_series.volume[i] > vMax) vMax = _series.volume[i];
      }
    }
    return ChartFrame(
      size: _size,
      plot: plot,
      priceRect: priceRect,
      volumeRect: volumeRect,
      priceAxis: Rect.fromLTWH(w, 0, _axisWidth, plotH),
      timeAxis: Rect.fromLTWH(0, plotH, _size.width, _timeAxisHeight),
      scale: scale,
      first: first,
      last: last,
      volumeMax: vMax,
      viewport: _view,
    );
  }

  void _rebuildShown(int from) {
    if (_chartType == ChartType.heikinAshi) {
      fillHeikinAshi(_series, _heikin, from);
    }
  }

  void _resetView() {
    _view = Viewport(
      barWidth: defaultBarWidth,
      rightIndex: (_series.count - 1 + rightMarginBars).toDouble(),
    );
  }

  void _clampView() {
    final w = _plotWidth;
    final n = _series.count;
    if (n == 0 || w <= 0) return;
    final lo = math.min(n - 1, keepVisibleBars).toDouble();
    final hi = n - 1 + w / _view.barWidth - keepVisibleBars;
    if (_view.rightIndex < lo) {
      _view = _view.copyWith(rightIndex: lo);
    } else if (_view.rightIndex > hi) {
      _view = _view.copyWith(rightIndex: math.max(lo, hi));
    }
  }

  void _changed({bool base = false}) {
    _clampView();
    _frame = null;
    if (base) {
      _lastBaseFrame = null;
      _baseSignal.fire();
    }
    _refreshCrosshair();
    _liveSignal.fire();
    _checkNeedOlder();
    notifyListeners();
  }

  void _scheduleNeedOlder() => scheduleMicrotask(_checkNeedOlder);

  void _checkNeedOlder() {
    final cb = onNeedOlder;
    if (cb == null || _atHistoryStart || _olderPending || _series.count == 0) {
      return;
    }
    final w = _plotWidth;
    if (w <= 0) return;
    if (_view.xToIndex(0, w) < needOlderBars) {
      _olderPending = true;
      cb();
    }
  }

  @override
  void dispose() {
    onNeedOlder = null;
    _baseSignal.dispose();
    _liveSignal.dispose();
    _crosshair.dispose();
    super.dispose();
  }
}
