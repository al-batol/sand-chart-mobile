import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';

import 'package:sandchart_chart/src/chart_controller.dart';
import 'package:sandchart_chart/src/engine/price_scale.dart';
import 'package:sandchart_chart/src/indicators/indicator_plot.dart';
import 'package:sandchart_chart/src/indicators/plot_painter.dart';

double _pow10(int n) => math.pow(10, n).toDouble();

/// Draws the price-pane series of [plots] over a `SandchartChart` that uses
/// the same [controller]. Put both in a `Stack` of the same size. It takes no
/// touches, so the chart's gestures keep working.
class IndicatorOverlay extends StatelessWidget {
  const IndicatorOverlay({
    required this.controller,
    required this.plots,
    required this.style,
    super.key,
  });

  final ChartController controller;

  /// Only the plots with [PlotPane.price] are drawn.
  final List<IndicatorPlot> plots;
  final IndicatorStyle style;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: RepaintBoundary(
      child: CustomPaint(
        size: Size.infinite,
        painter: IndicatorOverlayPainter(
          controller: controller,
          plots: [
            for (final p in plots)
              if (p.pane == PlotPane.price) p,
          ],
          style: style,
          scaler: MediaQuery.textScalerOf(context),
        ),
      ),
    ),
  );
}

class IndicatorOverlayPainter extends CustomPainter {
  IndicatorOverlayPainter({
    required this.controller,
    required this.plots,
    required this.style,
    required this.scaler,
  }) : super(
         repaint: Listenable.merge([
           controller.baseLayer,
           controller.liveLayer,
         ]),
       );

  final ChartController controller;
  final List<IndicatorPlot> plots;
  final IndicatorStyle style;
  final TextScaler scaler;

  @override
  void paint(Canvas canvas, Size size) {
    if (plots.isEmpty) return;
    final f = controller.frame;
    if (f.isEmpty || f.priceRect.isEmpty) return;
    final ticksPerUnit = _pow10(controller.priceScale);
    final shown = controller.shown;
    canvas
      ..save()
      ..clipRect(f.priceRect);
    for (final p in plots) {
      paintPlot(
        canvas,
        p,
        first: f.first,
        last: f.last,
        xOf: f.indexToX,
        yOf: (v) => f.priceToY(v * ticksPerUnit),
        barWidth: f.viewport.barWidth,
        baseline: f.priceRect.bottom,
        style: style,
        scaler: scaler,
        anchor: (i) => i >= 0 && i < shown.count
            ? (f.priceToY(shown.high[i]), f.priceToY(shown.low[i]))
            : (f.priceRect.top, f.priceRect.bottom),
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(IndicatorOverlayPainter old) =>
      old.controller != controller ||
      !_samePlots(old.plots, plots) ||
      old.style != style ||
      old.scaler != scaler;
}

bool _samePlots(List<IndicatorPlot> a, List<IndicatorPlot> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (!identical(a[i], b[i])) return false;
  }
  return true;
}

/// One indicator in a pane of its own under the chart, sharing the chart's
/// time axis through [controller]: same bars, same pan and zoom. It has its
/// own value scale (fitted to the visible bars) and value labels in a column
/// as wide as the chart's price axis. Dragging it pans the chart, pinching
/// zooms, a double tap goes back to the latest bar.
class IndicatorPane extends StatefulWidget {
  const IndicatorPane({
    required this.controller,
    required this.plot,
    required this.style,
    this.legendInset = 0,
    super.key,
  });

  final ChartController controller;
  final IndicatorPlot plot;
  final IndicatorStyle style;

  /// Space left free at the top for the app's legend chip; the series are
  /// drawn below it.
  final double legendInset;

  @override
  State<IndicatorPane> createState() => _IndicatorPaneState();
}

class _IndicatorPaneState extends State<IndicatorPane> {
  double lastScale = 1;
  int pointers = 0;

  ChartController get controller => widget.controller;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onScaleStart: (d) {
        lastScale = 1;
        pointers = d.pointerCount;
      },
      onScaleUpdate: (d) {
        if (d.pointerCount != pointers) {
          pointers = d.pointerCount;
          lastScale = d.horizontalScale;
          return;
        }
        if (d.pointerCount > 1) {
          final factor = d.horizontalScale / lastScale;
          lastScale = d.horizontalScale;
          if (factor.isFinite && factor > 0 && factor != 1) {
            controller.zoomAt(d.localFocalPoint.dx, factor);
          }
        }
        controller.panBy(Offset(d.focalPointDelta.dx, 0));
      },
      onDoubleTap: controller.scrollToLatest,
      child: Listener(
        onPointerSignal: (e) {
          if (e is PointerScrollEvent) {
            controller.zoomAt(
              e.localPosition.dx.clamp(0, controller.frame.plot.width),
              math.exp(-e.scrollDelta.dy / 300),
            );
          }
        },
        child: Semantics(
          label: widget.plot.label,
          image: true,
          child: RepaintBoundary(
            child: CustomPaint(
              size: Size.infinite,
              painter: IndicatorPanePainter(
                controller: controller,
                plot: widget.plot,
                style: widget.style,
                scaler: MediaQuery.textScalerOf(context),
                legendInset: widget.legendInset,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class IndicatorPanePainter extends CustomPainter {
  IndicatorPanePainter({
    required this.controller,
    required this.plot,
    required this.style,
    required this.scaler,
    this.legendInset = 0,
  }) : super(
         repaint: Listenable.merge([
           controller.baseLayer,
           controller.liveLayer,
           controller.crosshair,
         ]),
       );

  final ChartController controller;
  final IndicatorPlot plot;
  final IndicatorStyle style;
  final TextScaler scaler;
  final double legendInset;

  /// Space above and below the series, px.
  static const double pad = 6;

  /// Smallest spacing of two value labels, px.
  static const double minTickSpacing = 28;

  @override
  void paint(Canvas canvas, Size size) {
    final f = controller.frame;
    final plotRect = Rect.fromLTWH(0, 0, f.plot.width, size.height);
    final axis = Rect.fromLTWH(
      f.priceAxis.left,
      0,
      f.priceAxis.width,
      size.height,
    );
    final top = math.min(size.height, legendInset + pad);
    final bottom = math.max(top, size.height - pad);
    final h = bottom - top;
    if (f.isEmpty || h <= 0 || plotRect.width <= 0) return;
    final range = valueRange([plot], f.first, f.last);
    if (range == null) return;
    var (lo, hi) = range;
    if (lo == hi) {
      final d = lo == 0 ? 1.0 : lo.abs() * 0.01;
      lo -= d;
      hi += d;
    }
    final scale = PriceScale(lo, hi, h);
    double yOf(double v) => top + scale.toY(v);

    final gridPaint = Paint()..color = style.grid;
    final ticks = scale.ticks(math.max(1, (h / minTickSpacing).floor()));
    for (final t in ticks) {
      final y = yOf(t).roundToDouble() + 0.5;
      canvas.drawLine(Offset(0, y), Offset(plotRect.right, y), gridPaint);
      _label(canvas, formatIndicatorValue(t), axis.left + 4, y);
    }
    if (lo < 0 && hi > 0) {
      final y = yOf(0).roundToDouble() + 0.5;
      canvas.drawLine(
        Offset(0, y),
        Offset(plotRect.right, y),
        Paint()..color = style.zeroLine,
      );
    }

    canvas
      ..save()
      ..clipRect(plotRect);
    paintPlot(
      canvas,
      plot,
      first: f.first,
      last: f.last,
      xOf: f.indexToX,
      yOf: yOf,
      barWidth: f.viewport.barWidth,
      baseline: yOf(lo <= 0 && hi >= 0 ? 0 : (lo > 0 ? lo : hi)),
      style: style,
      scaler: scaler,
      anchor: (_) => (top, bottom),
    );
    final cross = controller.crosshair.value;
    if (cross != null) {
      final x = cross.position.dx.roundToDouble() + 0.5;
      canvas.drawLine(
        Offset(x, 0),
        Offset(x, size.height),
        Paint()..color = style.crosshair,
      );
    }
    canvas.restore();
  }

  void _label(Canvas canvas, String text, double x, double y) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: style.labelStyle.copyWith(color: style.axisText),
      ),
      textDirection: TextDirection.ltr,
      textScaler: scaler,
      maxLines: 1,
    )..layout();
    tp
      ..paint(canvas, Offset(x, y - tp.height / 2))
      ..dispose();
  }

  @override
  bool shouldRepaint(IndicatorPanePainter old) =>
      old.controller != controller ||
      !identical(old.plot, plot) ||
      old.style != style ||
      old.scaler != scaler ||
      old.legendInset != legendInset;
}

/// The values of [plot]'s line and histogram series at candle [index] (the
/// crosshair's bar, or the last bar), for a legend. Bands and markers are
/// left out; a gap gives NaN.
List<(PlotSeries, double)> plotValuesAt(IndicatorPlot plot, int index) => [
  for (final s in plot.series)
    if (s.kind == PlotKind.line || s.kind == PlotKind.histogram)
      (s, s.valueAt(index)),
];
