import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import 'package:sandchart_chart/src/chart_controller.dart';
import 'package:sandchart_chart/src/chart_style.dart';
import 'package:sandchart_chart/src/render/label_cache.dart';
import 'package:sandchart_chart/src/render/layers.dart';

/// The chart: draws the bars of [controller] in [style] and handles touch.
///
/// Gestures: one-finger drag pans (and flings); pinch zooms time around the
/// fingers; a vertical drag on the price axis stretches the price range; a
/// horizontal drag on the time axis zooms time; double-tap on the plot goes
/// back to the latest bar, on the price axis back to autoscale; long-press
/// shows the crosshair, which then follows the finger until a tap hides it.
class SandchartChart extends StatefulWidget {
  const SandchartChart({
    required this.controller,
    required this.style,
    this.onNeedOlder,
    this.priceLevels = const [],
    super.key,
  });

  final ChartController controller;
  final ChartStyle style;

  /// Convenience for [ChartController.onNeedOlder]; set when not null.
  final VoidCallback? onNeedOlder;

  /// Horizontal markers at these prices (ticks), e.g. an alert level.
  final List<int> priceLevels;

  @override
  State<SandchartChart> createState() => _SandchartChartState();
}

enum _Drag { none, plot, crosshair, priceAxis, timeAxis }

class _SandchartChartState extends State<SandchartChart>
    with SingleTickerProviderStateMixin {
  final LabelCache _cache = LabelCache();
  late final Ticker _ticker = createTicker(_onFlingTick);
  FrictionSimulation? _fling;
  double _flingLast = 0;

  _Drag _drag = _Drag.none;
  Offset _lastFocal = Offset.zero;
  double _lastScale = 1;
  int _pointers = 0;

  ChartController get _c => widget.controller;

  @override
  void initState() {
    super.initState();
    _applyOnNeedOlder();
  }

  @override
  void didUpdateWidget(SandchartChart old) {
    super.didUpdateWidget(old);
    if (old.style.axisTextStyle != widget.style.axisTextStyle) _cache.clear();
    _applyOnNeedOlder();
  }

  void _applyOnNeedOlder() {
    final cb = widget.onNeedOlder;
    if (cb != null) _c.onNeedOlder = cb;
  }

  @override
  void dispose() {
    _ticker.dispose();
    _cache.clear();
    super.dispose();
  }

  // ---- Fling --------------------------------------------------------------

  void _stopFling() {
    if (_ticker.isActive) _ticker.stop();
    _fling = null;
  }

  void _startFling(double velocityX) {
    _stopFling();
    if (velocityX.abs() < 50) return;
    _fling = FrictionSimulation(0.05, 0, velocityX);
    _flingLast = 0;
    _ticker.start();
  }

  void _onFlingTick(Duration elapsed) {
    final sim = _fling;
    if (sim == null) return;
    final t = elapsed.inMicroseconds / Duration.microsecondsPerSecond;
    final x = sim.x(t);
    _c.panBy(Offset(x - _flingLast, 0));
    _flingLast = x;
    if (sim.isDone(t)) _stopFling();
  }

  // ---- Gestures -----------------------------------------------------------

  void _onScaleStart(ScaleStartDetails d) {
    _stopFling();
    final f = _c.frame;
    _lastFocal = d.localFocalPoint;
    _lastScale = 1;
    _pointers = d.pointerCount;
    if (d.pointerCount > 1) {
      _drag = _Drag.plot;
    } else if (_c.crosshair.value != null) {
      _drag = _Drag.crosshair;
    } else if (f.priceAxis.contains(d.localFocalPoint)) {
      _drag = _Drag.priceAxis;
    } else if (f.timeAxis.contains(d.localFocalPoint)) {
      _drag = _Drag.timeAxis;
    } else {
      _drag = _Drag.plot;
    }
  }

  void _onScaleUpdate(ScaleUpdateDetails d) {
    final delta = d.localFocalPoint - _lastFocal;
    _lastFocal = d.localFocalPoint;
    if (d.pointerCount != _pointers) {
      // A finger joined or left: restart the pinch from here.
      _pointers = d.pointerCount;
      _lastScale = d.scale;
      if (_drag != _Drag.plot) _drag = _Drag.plot;
      return;
    }
    switch (_drag) {
      case _Drag.none:
        return;
      case _Drag.crosshair:
        _c.showCrosshair(d.localFocalPoint);
      case _Drag.priceAxis:
        // Dragging down widens the range.
        _c.scalePrice(math.exp(delta.dy / 150));
      case _Drag.timeAxis:
        // Dragging left compresses (more bars), right stretches.
        _c.zoomAt(_c.frame.plot.width, math.exp(delta.dx / 150));
      case _Drag.plot:
        if (d.pointerCount > 1) {
          final factor = d.horizontalScale / _lastScale;
          _lastScale = d.horizontalScale;
          if (factor.isFinite && factor > 0 && factor != 1) {
            _c.zoomAt(d.localFocalPoint.dx, factor);
          }
          _c.panBy(Offset(delta.dx, 0));
        } else {
          _c.panBy(delta);
        }
    }
  }

  void _onScaleEnd(ScaleEndDetails d) {
    if (_drag == _Drag.plot && d.pointerCount == 0 && _pointers == 1) {
      _startFling(d.velocity.pixelsPerSecond.dx);
    }
    _drag = _Drag.none;
  }

  void _onDoubleTapDown(TapDownDetails d) => _lastFocal = d.localPosition;

  void _onDoubleTap() {
    _stopFling();
    final f = _c.frame;
    if (f.priceAxis.contains(_lastFocal)) {
      _c.resetPriceScale();
    } else {
      _c.scrollToLatest();
    }
  }

  void _onPointerSignal(PointerSignalEvent e) {
    if (e is PointerScrollEvent) {
      final factor = math.exp(-e.scrollDelta.dy / 300);
      _c.zoomAt(e.localPosition.dx.clamp(0, _c.frame.plot.width), factor);
    }
  }

  @override
  Widget build(BuildContext context) {
    final style = widget.style;
    final scaler = MediaQuery.textScalerOf(context);
    final dpr = MediaQuery.devicePixelRatioOf(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = constraints.biggest;
        // A wider axis at large text so labels fit.
        final axisWidth = math.max(
          style.priceAxisWidth,
          style.priceAxisWidth * scaler.scale(1) * 0.85,
        );
        _c.layout(
          size,
          priceAxisWidth: axisWidth,
          timeAxisHeight: math.max(
            style.timeAxisHeight,
            scaler.scale(style.timeAxisHeight * 0.6) + 8,
          ),
        );
        Widget layer(CustomPainter p) => RepaintBoundary(
          child: CustomPaint(painter: p, size: size),
        );
        return Listener(
          onPointerSignal: _onPointerSignal,
          onPointerDown: (_) => _stopFling(),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onScaleStart: _onScaleStart,
            onScaleUpdate: _onScaleUpdate,
            onScaleEnd: _onScaleEnd,
            onDoubleTapDown: _onDoubleTapDown,
            onDoubleTap: _onDoubleTap,
            onTap: _c.hideCrosshair,
            onLongPressStart: (d) => _c.showCrosshair(d.localPosition),
            onLongPressMoveUpdate: (d) => _c.showCrosshair(d.localPosition),
            child: Semantics(
              label: 'Price chart',
              image: true,
              child: Stack(
                children: [
                  layer(
                    BasePainter(
                      controller: _c,
                      style: style,
                      cache: _cache,
                      scaler: scaler,
                      dpr: dpr,
                    ),
                  ),
                  layer(
                    LivePainter(
                      controller: _c,
                      style: style,
                      cache: _cache,
                      scaler: scaler,
                      dpr: dpr,
                      priceLevels: widget.priceLevels,
                    ),
                  ),
                  CustomPaint(
                    size: size,
                    painter: CrosshairPainter(
                      controller: _c,
                      style: style,
                      cache: _cache,
                      scaler: scaler,
                      dpr: dpr,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
