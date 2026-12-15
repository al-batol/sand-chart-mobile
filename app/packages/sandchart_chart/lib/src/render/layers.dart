import 'dart:math' as math;

import 'package:flutter/rendering.dart';

import 'package:sandchart_chart/src/chart_controller.dart';
import 'package:sandchart_chart/src/chart_style.dart';
import 'package:sandchart_chart/src/engine/time_axis.dart';
import 'package:sandchart_chart/src/engine/volume.dart';
import 'package:sandchart_chart/src/format.dart';
import 'package:sandchart_chart/src/render/label_cache.dart';
import 'package:sandchart_chart/src/render/series_painter.dart';

/// Smallest spacing of two price ticks in logical px.
const double minPriceTickSpacing = 56;

/// Horizontal padding inside axis labels.
const double labelPad = 6;

/// Price label of a (fractional) tick count, exact for whole ticks.
String priceLabel(double ticks, int priceScale) =>
    formatTicks(ticks.round(), priceScale);

List<double> priceTicks(ChartFrame f) => f.scale.ticks(
  math.max(2, (f.priceRect.height / minPriceTickSpacing).floor()),
);

void _hLine(Canvas c, double x0, double x1, double y, Paint p, double dpr) {
  final yy = ((y * dpr).floorToDouble() + 0.5) / dpr;
  c.drawLine(Offset(x0, yy), Offset(x1, yy), p);
}

void _vLine(Canvas c, double x, double y0, double y1, Paint p, double dpr) {
  final xx = ((x * dpr).floorToDouble() + 0.5) / dpr;
  c.drawLine(Offset(xx, y0), Offset(xx, y1), p);
}

void _dashedH(Canvas c, double x0, double x1, double y, Paint p, double dpr) {
  const dash = 4.0;
  const gap = 3.0;
  final yy = ((y * dpr).floorToDouble() + 0.5) / dpr;
  for (var x = x0; x < x1; x += dash + gap) {
    c.drawLine(Offset(x, yy), Offset(math.min(x1, x + dash), yy), p);
  }
}

void _dashedV(Canvas c, double x, double y0, double y1, Paint p, double dpr) {
  const dash = 4.0;
  const gap = 3.0;
  final xx = ((x * dpr).floorToDouble() + 0.5) / dpr;
  for (var y = y0; y < y1; y += dash + gap) {
    c.drawLine(Offset(xx, y), Offset(xx, math.min(y1, y + dash)), p);
  }
}

/// A filled label on the price axis centred on row [y].
void _axisTag(
  Canvas canvas,
  ChartFrame f,
  LabelCache cache,
  TextScaler scaler,
  ChartStyle style,
  String text,
  double y,
  Color bg,
  Color fg,
) {
  final tp = cache.get(text, style.axisTextStyle.copyWith(color: fg), scaler);
  final h = tp.height + 4;
  final top = (y - h / 2).clamp(0, math.max(0, f.plot.bottom - h)).toDouble();
  final r = Rect.fromLTWH(f.priceAxis.left, top, f.priceAxis.width, h);
  canvas.drawRect(r, Paint()..color = bg);
  tp.paint(canvas, Offset(r.left + labelPad, top + 2));
}

/// History layer: background, grid, axes, and every bar but the last.
class BasePainter extends CustomPainter {
  BasePainter({
    required this.controller,
    required this.style,
    required this.cache,
    required this.scaler,
    required this.dpr,
  }) : super(repaint: controller.baseLayer);

  final ChartController controller;
  final ChartStyle style;
  final LabelCache cache;
  final TextScaler scaler;
  final double dpr;

  @override
  void paint(Canvas canvas, Size size) {
    final c = controller;
    final f = c.frame;
    c.markBasePainted(f);
    canvas.drawRect(Offset.zero & size, Paint()..color = style.background);
    final grid = Paint()
      ..color = style.grid
      ..strokeWidth = 1 / dpr;
    final ticks = priceTicks(f);
    for (final t in ticks) {
      _hLine(canvas, 0, f.plot.right, f.priceToY(t), grid, dpr);
    }
    final s = c.series;
    final marks = timeMarks(
      s.time,
      s.count,
      f.first,
      f.last,
      f.viewport.barWidth,
      f.plot.width,
      f.indexToX,
    );
    for (final i in marks) {
      _vLine(canvas, f.indexToX(i), 0, f.plot.bottom, grid, dpr);
    }

    // History bars: all on screen but the live (last) one.
    final lastHist = math.min(f.last, s.count - 2);
    canvas
      ..save()
      ..clipRect(f.plot);
    if (f.volumeRect != null) {
      paintVolume(
        canvas,
        f,
        style,
        s,
        f.first,
        lastHist,
        dpr,
        gap: c.volumeMode == VolumeMode.pane ? volumePaneGap : 0,
      );
    }
    canvas
      ..save()
      ..clipRect(f.priceRect);
    final lineType =
        c.chartType == ChartType.line || c.chartType == ChartType.area;
    // A line needs the segment into the first visible bar from the one before.
    final from = lineType ? math.max(0, f.first - 1) : f.first;
    paintSeries(canvas, f, style, c.chartType, c.shown, from, lastHist, dpr);
    canvas
      ..restore()
      ..restore();

    final axis = Paint()
      ..color = style.axisLine
      ..strokeWidth = 1 / dpr;
    if (c.volumeMode == VolumeMode.pane && f.volumeRect != null) {
      _hLine(canvas, 0, size.width, f.volumeRect!.top, axis, dpr);
    }
    // Price axis.
    canvas.drawRect(f.priceAxis, Paint()..color = style.background);
    _vLine(canvas, f.priceAxis.left, 0, f.plot.bottom, axis, dpr);
    final text = style.axisTextStyle.copyWith(color: style.axisText);
    for (final t in ticks) {
      final y = f.priceToY(t);
      final tp = cache.get(priceLabel(t, c.priceScale), text, scaler);
      if (y - tp.height / 2 < 0 || y + tp.height / 2 > f.priceRect.bottom) {
        continue;
      }
      tp.paint(canvas, Offset(f.priceAxis.left + labelPad, y - tp.height / 2));
    }
    if (c.volumeMode == VolumeMode.pane &&
        f.volumeRect != null &&
        f.volumeMax > 0) {
      final tp = cache.get(formatVolume(f.volumeMax, c.qtyScale), text, scaler);
      final y = f.volumeRect!.top + volumePaneGap;
      if (y + tp.height / 2 <= f.plot.bottom) {
        tp.paint(
          canvas,
          Offset(f.priceAxis.left + labelPad, y - tp.height / 2),
        );
      }
    }
    // Time axis.
    canvas.drawRect(f.timeAxis, Paint()..color = style.background);
    _hLine(canvas, 0, size.width, f.timeAxis.top, axis, dpr);
    final step = barStepMs(s.time, s.count);
    for (final i in marks) {
      final label = formatTimeLabel(
        s.time[i].toInt(),
        step,
        i > 0 ? s.time[i - 1].toInt() : null,
      );
      final tp = cache.get(label, text, scaler);
      final x = f.indexToX(i) - tp.width / 2;
      if (x < 0 || x + tp.width > f.plot.right) continue;
      tp.paint(
        canvas,
        Offset(x, f.timeAxis.top + (f.timeAxis.height - tp.height) / 2),
      );
    }
  }

  @override
  bool shouldRepaint(BasePainter old) =>
      old.controller != controller ||
      old.style != style ||
      old.scaler != scaler ||
      old.dpr != dpr;
}

/// Live layer: the forming (last) bar, the last-price line and its label,
/// and the price level markers.
class LivePainter extends CustomPainter {
  LivePainter({
    required this.controller,
    required this.style,
    required this.cache,
    required this.scaler,
    required this.dpr,
    this.priceLevels = const [],
  }) : super(repaint: controller.liveLayer);

  final ChartController controller;
  final ChartStyle style;
  final LabelCache cache;
  final TextScaler scaler;
  final double dpr;
  final List<int> priceLevels;

  @override
  void paint(Canvas canvas, Size size) {
    final c = controller;
    final s = c.series;
    if (s.count == 0) return;
    final f = c.frame;
    final i = s.count - 1;
    final lineType =
        c.chartType == ChartType.line || c.chartType == ChartType.area;
    if (i >= f.first && i <= f.last + 1) {
      canvas
        ..save()
        ..clipRect(f.plot);
      if (f.volumeRect != null) {
        paintVolume(
          canvas,
          f,
          style,
          s,
          i,
          i,
          dpr,
          gap: c.volumeMode == VolumeMode.pane ? volumePaneGap : 0,
        );
      }
      canvas.clipRect(f.priceRect);
      paintSeries(
        canvas,
        f,
        style,
        c.chartType,
        c.shown,
        lineType ? math.max(0, i - 1) : i,
        i,
        dpr,
      );
      canvas.restore();
    }

    final levelPaint = Paint()
      ..color = style.crosshair
      ..strokeWidth = 1 / dpr;
    for (final level in priceLevels) {
      final y = f.priceToY(level.toDouble());
      if (y < f.priceRect.top || y > f.priceRect.bottom) continue;
      _dashedH(canvas, 0, f.plot.right, y, levelPaint, dpr);
      _axisTag(
        canvas,
        f,
        cache,
        scaler,
        style,
        formatTicks(level, c.priceScale),
        y,
        style.crosshairLabel,
        style.crosshairLabelText,
      );
    }

    // Last price: the real close, also in Heikin Ashi.
    final close = s.close[i];
    final y = f.priceToY(close);
    if (y >= f.priceRect.top && y <= f.priceRect.bottom) {
      final p = Paint()
        ..color = style.lastPriceLine
        ..strokeWidth = 1 / dpr;
      _dashedH(canvas, 0, f.plot.right, y, p, dpr);
      _axisTag(
        canvas,
        f,
        cache,
        scaler,
        style,
        priceLabel(close, c.priceScale),
        y,
        style.lastPriceLine,
        style.lastPriceText,
      );
    }
  }

  @override
  bool shouldRepaint(LivePainter old) =>
      old.controller != controller ||
      old.style != style ||
      old.scaler != scaler ||
      old.dpr != dpr ||
      !_sameLevels(old.priceLevels, priceLevels);

  static bool _sameLevels(List<int> a, List<int> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}

/// Crosshair layer: dashed lines and the price and time labels.
class CrosshairPainter extends CustomPainter {
  CrosshairPainter({
    required this.controller,
    required this.style,
    required this.cache,
    required this.scaler,
    required this.dpr,
  }) : super(repaint: controller.crosshair);

  final ChartController controller;
  final ChartStyle style;
  final LabelCache cache;
  final TextScaler scaler;
  final double dpr;

  @override
  void paint(Canvas canvas, Size size) {
    final ch = controller.crosshair.value;
    if (ch == null) return;
    final f = controller.frame;
    final p = Paint()
      ..color = style.crosshair
      ..strokeWidth = 1 / dpr;
    final (x, y) = (ch.position.dx, ch.position.dy);
    _dashedV(canvas, x, 0, f.plot.bottom, p, dpr);
    _dashedH(canvas, 0, f.plot.right, y, p, dpr);

    final inPrice = y >= f.priceRect.top && y <= f.priceRect.bottom;
    final label = inPrice
        ? priceLabel(ch.price, controller.priceScale)
        : formatVolume(_volumeAt(f, y), controller.qtyScale);
    _axisTag(
      canvas,
      f,
      cache,
      scaler,
      style,
      label,
      y,
      style.crosshairLabel,
      style.crosshairLabelText,
    );

    final i = ch.index;
    if (i != null) {
      final s = controller.series;
      final text = formatCrosshairTime(
        s.time[i].toInt(),
        barStepMs(s.time, s.count),
      );
      final tp = cache.get(
        text,
        style.axisTextStyle.copyWith(color: style.crosshairLabelText),
        scaler,
      );
      final w = tp.width + 2 * labelPad;
      final left = (x - w / 2)
          .clamp(0, math.max(0, f.plot.right - w))
          .toDouble();
      final r = Rect.fromLTWH(left, f.timeAxis.top, w, f.timeAxis.height);
      canvas.drawRect(r, Paint()..color = style.crosshairLabel);
      tp.paint(
        canvas,
        Offset(left + labelPad, r.top + (r.height - tp.height) / 2),
      );
    }
  }

  double _volumeAt(ChartFrame f, double y) {
    final r = f.volumeRect;
    if (r == null) return 0;
    final h = r.height - volumePaneGap;
    return h > 0 ? math.max(0, f.volumeMax * (r.bottom - y) / h) : 0;
  }

  @override
  bool shouldRepaint(CrosshairPainter old) =>
      old.controller != controller ||
      old.style != style ||
      old.scaler != scaler ||
      old.dpr != dpr;
}
