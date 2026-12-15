import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

/// How a plotted series is drawn (the module's `SeriesKind`).
enum PlotKind { line, histogram, markers, band }

/// Where an indicator's series are drawn.
enum PlotPane {
  /// Over the candles, in prices.
  price,

  /// In a pane of its own under the chart, on its own value scale.
  own,
}

enum PlotMarkerShape { up, down, dot }

/// A mark at one bar of the chart.
@immutable
class PlotMarker {
  const PlotMarker({required this.index, required this.shape, this.text});

  /// Index into the chart's candles (`ChartController.candles`).
  final int index;
  final PlotMarkerShape shape;
  final String? text;

  @override
  bool operator ==(Object other) =>
      other is PlotMarker &&
      other.index == index &&
      other.shape == shape &&
      other.text == text;

  @override
  int get hashCode => Object.hash(index, shape, text);
}

/// One computed series, aligned to the chart's candles: `values[i]` belongs
/// to candle `offset + i`. Values are in price units (not ticks) for the price
/// pane and in the indicator's own units for an own pane; NaN is a gap.
@immutable
class PlotSeries {
  PlotSeries({
    required this.id,
    required this.kind,
    required this.color,
    Float64List? values,
    this.offset = 0,
    this.markers = const [],
    this.bandFrom,
    this.bandTo,
  }) : values = values ?? Float64List(0);

  final String id;
  final PlotKind kind;
  final Color color;
  final Float64List values;

  /// Chart candle index of `values[0]`. May be negative when the indicator
  /// covers bars the chart has not loaded.
  final int offset;
  final List<PlotMarker> markers;

  /// For a [PlotKind.band]: the ids of the two line series it fills between.
  final String? bandFrom;
  final String? bandTo;

  /// The value at chart candle [index], NaN outside the series.
  double valueAt(int index) {
    final i = index - offset;
    return i >= 0 && i < values.length ? values[i] : double.nan;
  }
}

/// The series of one indicator instance that go in one place: the price pane
/// or one own pane.
@immutable
class IndicatorPlot {
  const IndicatorPlot({
    required this.id,
    required this.label,
    required this.pane,
    required this.series,
  });

  /// The instance id.
  final String id;

  /// Legend text, e.g. `RSI 14`.
  final String label;
  final PlotPane pane;
  final List<PlotSeries> series;

  PlotSeries? seriesById(String id) {
    for (final s in series) {
      if (s.id == id) return s;
    }
    return null;
  }
}

/// Colours and sizes of indicator drawing. The app builds it from its theme
/// (series palette and design tokens).
@immutable
class IndicatorStyle {
  const IndicatorStyle({
    required this.grid,
    required this.axisText,
    required this.zeroLine,
    required this.crosshair,
    required this.labelStyle,
    this.lineWidth = 1.5,
    this.bandOpacity = 0.12,
    this.histogramOpacity = 0.6,
    this.markerSize = 7,
  });

  final Color grid;
  final Color axisText;

  /// The 0 line of an own pane.
  final Color zeroLine;
  final Color crosshair;

  /// Axis and legend labels.
  final TextStyle labelStyle;
  final double lineWidth;
  final double bandOpacity;
  final double histogramOpacity;
  final double markerSize;

  @override
  bool operator ==(Object other) =>
      other is IndicatorStyle &&
      other.grid == grid &&
      other.axisText == axisText &&
      other.zeroLine == zeroLine &&
      other.crosshair == crosshair &&
      other.labelStyle == labelStyle &&
      other.lineWidth == lineWidth &&
      other.bandOpacity == bandOpacity &&
      other.histogramOpacity == histogramOpacity &&
      other.markerSize == markerSize;

  @override
  int get hashCode => Object.hash(
    grid,
    axisText,
    zeroLine,
    crosshair,
    labelStyle,
    lineWidth,
    bandOpacity,
    histogramOpacity,
    markerSize,
  );
}

/// A short label for an indicator value: at most about 6 significant digits,
/// thousands as `k`/`M` for large values.
String formatIndicatorValue(double v) {
  if (v.isNaN) return '–';
  if (v.isInfinite) return v > 0 ? '∞' : '-∞';
  final a = v.abs();
  if (a >= 1e9) return '${(v / 1e9).toStringAsFixed(2)}B';
  if (a >= 1e6) return '${(v / 1e6).toStringAsFixed(2)}M';
  if (a >= 1e5) return '${(v / 1e3).toStringAsFixed(1)}k';
  final decimals = a >= 1000
      ? 0
      : a >= 100
      ? 1
      : a >= 1
      ? 2
      : a >= 0.01
      ? 4
      : a == 0
      ? 0
      : 6;
  return v.toStringAsFixed(decimals);
}

/// The smallest and largest finite value of [plots] over the candles
/// `first..last`, ignoring markers and bands; null when there is none.
(double, double)? valueRange(
  Iterable<IndicatorPlot> plots,
  int first,
  int last,
) {
  var lo = double.infinity;
  var hi = double.negativeInfinity;
  for (final p in plots) {
    for (final s in p.series) {
      if (s.kind == PlotKind.markers || s.kind == PlotKind.band) continue;
      final from = first < s.offset ? s.offset : first;
      final to = last >= s.offset + s.values.length
          ? s.offset + s.values.length - 1
          : last;
      for (var i = from; i <= to; i++) {
        final v = s.values[i - s.offset];
        if (!v.isFinite) continue;
        if (v < lo) lo = v;
        if (v > hi) hi = v;
      }
      if (s.kind == PlotKind.histogram) {
        if (0 < lo) lo = 0;
        if (0 > hi) hi = 0;
      }
    }
  }
  return lo <= hi ? (lo, hi) : null;
}
