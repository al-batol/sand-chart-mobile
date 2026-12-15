import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';

import 'package:sandchart_chart/src/chart_controller.dart';
import 'package:sandchart_chart/src/chart_style.dart';
import 'package:sandchart_chart/src/engine/series.dart';

const double _bodyRatio = 0.72;

/// Body and wick widths of a bar slot in device px; the wick sits exactly in
/// the middle of the body. Ported from upstream `types/candles.ts`.
({int bodyW, int wickW}) candleBody(double barWidth, double dpr) {
  final px = math.max(1, dpr.round());
  final slot = barWidth * dpr;
  var bodyW = math.max(1, (slot * _bodyRatio).round());
  if (slot >= 3 && bodyW > slot - 1) bodyW = (slot - 1).floor();
  final wickW = math.min(px, bodyW);
  if ((bodyW - wickW).isOdd) bodyW = math.max(wickW, bodyW - 1);
  return (bodyW: bodyW, wickW: wickW);
}

/// Draws bars `from..to` (inclusive) of [s] in the chart type of [type] into
/// the price rect of [f]. Pixel edges are snapped to device pixels.
void paintSeries(
  Canvas canvas,
  ChartFrame f,
  ChartStyle style,
  ChartType type,
  Series s,
  int from,
  int to,
  double dpr,
) {
  if (to < from || f.priceRect.height <= 0) return;
  switch (type) {
    case ChartType.candles:
    case ChartType.heikinAshi:
      _paintCandles(canvas, f, style, s, from, to, dpr);
    case ChartType.bars:
      _paintBars(canvas, f, style, s, from, to, dpr);
    case ChartType.line:
      _paintLine(canvas, f, style, s, from, to, dpr, area: false);
    case ChartType.area:
      _paintLine(canvas, f, style, s, from, to, dpr, area: true);
  }
}

double _snap(double v, double dpr) => (v * dpr).roundToDouble() / dpr;

void _paintCandles(
  Canvas canvas,
  ChartFrame f,
  ChartStyle style,
  Series s,
  int from,
  int to,
  double dpr,
) {
  final (:bodyW, :wickW) = candleBody(f.viewport.barWidth, dpr);
  final px = 1 / dpr;
  final bw = bodyW / dpr;
  final ww = wickW / dpr;
  final wickOff = (bodyW - wickW) / 2 / dpr;
  final upWicks = Path();
  final downWicks = Path();
  final upBodies = Path();
  final downBodies = Path();
  for (var i = from; i <= to; i++) {
    final up = s.close[i] >= s.open[i];
    final left = _snap(f.indexToX(i) - bw / 2, dpr);
    final hi = _snap(f.priceToY(s.high[i]), dpr);
    final lo = _snap(f.priceToY(s.low[i]), dpr);
    final top = _snap(f.priceToY(math.max(s.open[i], s.close[i])), dpr);
    final bottom = _snap(f.priceToY(math.min(s.open[i], s.close[i])), dpr);
    (up ? upWicks : downWicks).addRect(
      Rect.fromLTWH(left + wickOff, hi, ww, math.max(px, lo - hi)),
    );
    // A body shorter than 1 px is drawn as a 1 px line.
    (up ? upBodies : downBodies).addRect(
      Rect.fromLTWH(left, top, bw, math.max(px, bottom - top)),
    );
  }
  final paint = Paint()..isAntiAlias = false;
  canvas
    ..drawPath(upWicks, paint..color = style.upWick)
    ..drawPath(downWicks, paint..color = style.downWick)
    ..drawPath(upBodies, paint..color = style.up)
    ..drawPath(downBodies, paint..color = style.down);
}

void _paintBars(
  Canvas canvas,
  ChartFrame f,
  ChartStyle style,
  Series s,
  int from,
  int to,
  double dpr,
) {
  final (:bodyW, :wickW) = candleBody(f.viewport.barWidth, dpr);
  final px = 1 / dpr;
  final ww = wickW / dpr;
  final half = bodyW / 2 / dpr;
  final up = Path();
  final down = Path();
  for (var i = from; i <= to; i++) {
    final p = s.close[i] >= s.open[i] ? up : down;
    final x = _snap(f.indexToX(i) - ww / 2, dpr);
    final hi = _snap(f.priceToY(s.high[i]), dpr);
    final lo = _snap(f.priceToY(s.low[i]), dpr);
    final o = _snap(f.priceToY(s.open[i]), dpr);
    final c = _snap(f.priceToY(s.close[i]), dpr);
    p.addRect(Rect.fromLTWH(x, hi, ww, math.max(px, lo - hi)));
    if (half >= 2 * px) {
      p
        ..addRect(Rect.fromLTWH(x - half + ww, o, half - ww, ww))
        ..addRect(Rect.fromLTWH(x + ww, c, half - ww, ww));
    }
  }
  final paint = Paint()..isAntiAlias = false;
  canvas
    ..drawPath(up, paint..color = style.up)
    ..drawPath(down, paint..color = style.down);
}

void _paintLine(
  Canvas canvas,
  ChartFrame f,
  ChartStyle style,
  Series s,
  int from,
  int to,
  double dpr, {
  required bool area,
}) {
  final points = <Offset>[
    for (var i = from; i <= to; i++)
      Offset(f.indexToX(i), f.priceToY(s.close[i])),
  ];
  if (points.isEmpty) return;
  if (points.length == 1) {
    canvas.drawCircle(points.first, 1.5, Paint()..color = style.seriesLine);
    return;
  }
  if (area) {
    final fill = Path()..moveTo(points.first.dx, f.priceRect.bottom);
    for (final p in points) {
      fill.lineTo(p.dx, p.dy);
    }
    fill
      ..lineTo(points.last.dx, f.priceRect.bottom)
      ..close();
    canvas.drawPath(
      fill,
      Paint()..color = style.seriesLine.withValues(alpha: style.areaOpacity),
    );
  }
  canvas.drawPoints(
    ui.PointMode.polygon,
    points,
    Paint()
      ..color = style.seriesLine
      ..strokeWidth = 1.5
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke,
  );
}

/// Volume bars `from..to` scaled so [ChartFrame.volumeMax] fills the volume
/// rect (less a gap in pane mode).
void paintVolume(
  Canvas canvas,
  ChartFrame f,
  ChartStyle style,
  Series s,
  int from,
  int to,
  double dpr, {
  required double gap,
}) {
  final r = f.volumeRect;
  if (r == null || f.volumeMax <= 0 || to < from) return;
  final (:bodyW, wickW: _) = candleBody(f.viewport.barWidth, dpr);
  final bw = bodyW / dpr;
  final h = r.height - gap;
  if (h <= 0) return;
  final base = _snap(r.bottom, dpr);
  final up = Path();
  final down = Path();
  for (var i = from; i <= to; i++) {
    final vh = _snap(s.volume[i] / f.volumeMax * h, dpr);
    if (vh <= 0) continue;
    final left = _snap(f.indexToX(i) - bw / 2, dpr);
    (s.close[i] >= s.open[i] ? up : down).addRect(
      Rect.fromLTWH(left, base - vh, bw, vh),
    );
  }
  final paint = Paint()..isAntiAlias = false;
  canvas
    ..drawPath(up, paint..color = style.volumeUp)
    ..drawPath(down, paint..color = style.volumeDown);
}
