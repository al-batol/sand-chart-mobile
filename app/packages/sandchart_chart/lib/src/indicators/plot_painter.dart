import 'dart:math' as math;

import 'package:flutter/rendering.dart';

import 'package:sandchart_chart/src/indicators/indicator_plot.dart';

/// Where a marker sits at a bar: (row of the bar's top, row of its bottom).
typedef MarkerAnchor = (double top, double bottom) Function(int index);

/// Draws the series of [plot] for the candles `first..last`.
///
/// [xOf] maps a candle index to the bar centre, [yOf] a value to a row.
/// [barWidth] is the width of one bar in px (histogram bars use 70% of it).
/// [baseline] is the histogram's zero row. Markers sit above or below the row
/// pair from [anchor].
void paintPlot(
  Canvas canvas,
  IndicatorPlot plot, {
  required int first,
  required int last,
  required double Function(int index) xOf,
  required double Function(double value) yOf,
  required double barWidth,
  required double baseline,
  required IndicatorStyle style,
  required MarkerAnchor anchor,
  required TextScaler scaler,
}) {
  if (last < first) return;
  // Bands under lines, lines over histograms: fills first.
  for (final s in plot.series) {
    if (s.kind != PlotKind.band) continue;
    final a = plot.seriesById(s.bandFrom ?? '');
    final b = plot.seriesById(s.bandTo ?? '');
    if (a != null && b != null) {
      _band(canvas, a, b, s.color, first, last, xOf, yOf, style);
    }
  }
  for (final s in plot.series) {
    if (s.kind == PlotKind.histogram) {
      _histogram(canvas, s, first, last, xOf, yOf, barWidth, baseline, style);
    }
  }
  for (final s in plot.series) {
    if (s.kind == PlotKind.line) _line(canvas, s, first, last, xOf, yOf, style);
  }
  for (final s in plot.series) {
    if (s.kind == PlotKind.markers) {
      _markers(canvas, s, first, last, xOf, anchor, style, scaler);
    }
  }
}

/// The visible part of [s]: candle indices clipped to its values.
(int, int) _span(PlotSeries s, int first, int last) =>
    (math.max(first, s.offset), math.min(last, s.offset + s.values.length - 1));

void _line(
  Canvas canvas,
  PlotSeries s,
  int first,
  int last,
  double Function(int) xOf,
  double Function(double) yOf,
  IndicatorStyle style,
) {
  // One bar past each edge so the line runs off screen instead of stopping.
  final (from, to) = _span(s, first - 1, last + 1);
  final path = Path();
  var pen = false;
  for (var i = from; i <= to; i++) {
    final v = s.values[i - s.offset];
    if (!v.isFinite) {
      pen = false;
      continue;
    }
    final x = xOf(i);
    final y = yOf(v);
    if (pen) {
      path.lineTo(x, y);
    } else {
      path.moveTo(x, y);
      pen = true;
    }
  }
  canvas.drawPath(
    path,
    Paint()
      ..color = s.color
      ..style = PaintingStyle.stroke
      ..strokeWidth = style.lineWidth
      ..strokeJoin = StrokeJoin.round
      ..isAntiAlias = true,
  );
}

void _histogram(
  Canvas canvas,
  PlotSeries s,
  int first,
  int last,
  double Function(int) xOf,
  double Function(double) yOf,
  double barWidth,
  double baseline,
  IndicatorStyle style,
) {
  final (from, to) = _span(s, first, last);
  final w = math.max(1, barWidth * 0.7).toDouble();
  final paint = Paint()
    ..color = s.color.withValues(alpha: style.histogramOpacity);
  for (var i = from; i <= to; i++) {
    final v = s.values[i - s.offset];
    if (!v.isFinite) continue;
    final x = xOf(i);
    final y = yOf(v);
    canvas.drawRect(
      Rect.fromLTRB(
        x - w / 2,
        math.min(y, baseline),
        x + w / 2,
        math.max(y, baseline),
      ),
      paint,
    );
  }
}

void _band(
  Canvas canvas,
  PlotSeries a,
  PlotSeries b,
  Color color,
  int first,
  int last,
  double Function(int) xOf,
  double Function(double) yOf,
  IndicatorStyle style,
) {
  final paint = Paint()..color = color.withValues(alpha: style.bandOpacity);
  // Fill each run of bars where both lines have a value as one polygon.
  final upper = <Offset>[];
  final lower = <Offset>[];
  void flush() {
    if (upper.length >= 2) {
      final path = Path()..addPolygon([...upper, ...lower.reversed], true);
      canvas.drawPath(path, paint);
    }
    upper.clear();
    lower.clear();
  }

  for (var i = first - 1; i <= last + 1; i++) {
    final va = a.valueAt(i);
    final vb = b.valueAt(i);
    if (!va.isFinite || !vb.isFinite) {
      flush();
      continue;
    }
    final x = xOf(i);
    upper.add(Offset(x, yOf(va)));
    lower.add(Offset(x, yOf(vb)));
  }
  flush();
}

void _markers(
  Canvas canvas,
  PlotSeries s,
  int first,
  int last,
  double Function(int) xOf,
  MarkerAnchor anchor,
  IndicatorStyle style,
  TextScaler scaler,
) {
  final paint = Paint()
    ..color = s.color
    ..isAntiAlias = true;
  final size = style.markerSize;
  final gap = size / 2;
  for (final m in s.markers) {
    if (m.index < first || m.index > last) continue;
    final x = xOf(m.index);
    final (top, bottom) = anchor(m.index);
    double textY;
    switch (m.shape) {
      case PlotMarkerShape.up:
        // Under the bar, pointing up at it.
        final tip = bottom + gap;
        canvas.drawPath(
          Path()
            ..moveTo(x, tip)
            ..lineTo(x - size / 2, tip + size)
            ..lineTo(x + size / 2, tip + size)
            ..close(),
          paint,
        );
        textY = tip + size + 2;
      case PlotMarkerShape.down:
        final tip = top - gap;
        canvas.drawPath(
          Path()
            ..moveTo(x, tip)
            ..lineTo(x - size / 2, tip - size)
            ..lineTo(x + size / 2, tip - size)
            ..close(),
          paint,
        );
        textY = double.negativeInfinity; // above, set after measuring
      case PlotMarkerShape.dot:
        canvas.drawCircle(Offset(x, top - gap - size / 2), size / 3, paint);
        textY = double.negativeInfinity;
    }
    final text = m.text;
    if (text == null || text.isEmpty) continue;
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: style.labelStyle.copyWith(color: s.color),
      ),
      textDirection: TextDirection.ltr,
      textScaler: scaler,
      maxLines: 1,
    )..layout();
    if (textY == double.negativeInfinity) {
      textY = top - gap - size - 2 - tp.height;
    }
    tp
      ..paint(canvas, Offset(x - tp.width / 2, textY))
      ..dispose();
  }
}
