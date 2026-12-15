import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import 'package:sandchart_chart/src/chart_controller.dart';
import 'package:sandchart_chart/src/drawings/coords.dart';
import 'package:sandchart_chart/src/drawings/drawing_controller.dart';
import 'package:sandchart_chart/src/drawings/model.dart';
import 'package:sandchart_chart/src/drawings/registry.dart';
import 'package:sandchart_chart/src/drawings/tool_def.dart';

/// Paints [drawings] over a `SandchartChart` that shares [chart], and takes
/// the touches that belong to them. Put both in one `Stack`, the layer on
/// top.
///
/// A finger goes to the drawings only while a tool is picked or when it lands
/// on the selected, unlocked drawing; everywhere else it falls through to the
/// chart, so pan, pinch and the crosshair keep working. A tap anywhere (also
/// one the chart takes) selects the drawing under it.
class DrawingLayer extends StatefulWidget {
  const DrawingLayer({
    required this.chart,
    required this.drawings,
    required this.step,
    required this.theme,
    super.key,
  });

  final ChartController chart;
  final DrawingController drawings;

  /// The bar step of the timeframe on screen.
  final BarStep step;
  final DrawingTheme theme;

  @override
  State<DrawingLayer> createState() => _DrawingLayerState();
}

class _DrawingLayerState extends State<DrawingLayer> {
  DrawingCoords? _coords;
  Object? _coordsKey;

  // A tap seen by the outer listener.
  int? _tapPointer;
  Offset _tapAt = Offset.zero;
  bool _tapMoved = false;

  DrawingCoords get _c {
    final ch = widget.chart;
    final key = (ch.frame, ch.series.count, widget.step);
    if (key != _coordsKey || _coords == null) {
      _coords = DrawingCoords.of(ch, widget.step);
      _coordsKey = key;
    }
    return _coords!;
  }

  void _outerDown(PointerDownEvent e) {
    if (_tapPointer != null) {
      _tapMoved = true; // a second finger: not a tap
      return;
    }
    _tapPointer = e.pointer;
    _tapAt = e.localPosition;
    _tapMoved = false;
  }

  void _outerMove(PointerMoveEvent e) {
    if (e.pointer == _tapPointer &&
        (e.localPosition - _tapAt).distance > DrawingTouch.slop) {
      _tapMoved = true;
    }
  }

  void _outerUp(PointerUpEvent e) {
    if (e.pointer != _tapPointer) return;
    _tapPointer = null;
    if (!_tapMoved) widget.drawings.tap(e.localPosition, _c);
  }

  void _outerCancel(PointerCancelEvent e) {
    if (e.pointer == _tapPointer) _tapPointer = null;
  }

  @override
  Widget build(BuildContext context) {
    final d = widget.drawings;
    final scaler = MediaQuery.textScalerOf(context);
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: _outerDown,
      onPointerMove: _outerMove,
      onPointerUp: _outerUp,
      onPointerCancel: _outerCancel,
      child: Stack(
        fit: StackFit.expand,
        children: [
          IgnorePointer(
            child: RepaintBoundary(
              child: CustomPaint(
                painter: _DrawingPainter(
                  chart: widget.chart,
                  drawings: d,
                  coords: () => _c,
                  theme: widget.theme,
                  scaler: scaler,
                ),
              ),
            ),
          ),
          _HitGate(
            claims: (p) => d.claims(p, _c),
            child: Listener(
              behavior: HitTestBehavior.opaque,
              onPointerDown: (e) =>
                  d.pointerDown(e.pointer, e.localPosition, _c),
              onPointerMove: (e) =>
                  d.pointerMove(e.pointer, e.localPosition, _c),
              onPointerUp: (e) => d.pointerUp(e.pointer, e.localPosition, _c),
              onPointerCancel: (e) => d.pointerCancel(e.pointer),
              child: const SizedBox.expand(),
            ),
          ),
        ],
      ),
    );
  }
}

/// Lets a pointer reach its child only where [claims] says so; elsewhere the
/// widgets below in the stack get it.
class _HitGate extends SingleChildRenderObjectWidget {
  const _HitGate({required this.claims, super.child});

  final bool Function(Offset) claims;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderHitGate(claims);

  @override
  void updateRenderObject(BuildContext context, _RenderHitGate renderObject) =>
      renderObject.claims = claims;
}

class _RenderHitGate extends RenderProxyBox {
  _RenderHitGate(this.claims);

  bool Function(Offset) claims;

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    if (!size.contains(position) || !claims(position)) return false;
    return super.hitTest(result, position: position);
  }
}

class _DrawingPainter extends CustomPainter {
  _DrawingPainter({
    required this.chart,
    required this.drawings,
    required this.coords,
    required this.theme,
    required this.scaler,
  }) : super(repaint: Listenable.merge([chart, drawings]));

  final ChartController chart;
  final DrawingController drawings;
  final DrawingCoords Function() coords;
  final DrawingTheme theme;
  final TextScaler scaler;

  DrawLook _look(ChartDrawing d) => DrawLook(
    color: theme.color(d.style.color),
    width: d.style.width.toDouble(),
    dash: d.style.dash,
    theme: theme,
    textScaler: scaler,
  );

  @override
  void paint(Canvas canvas, Size size) {
    final c = coords();
    if (c.count == 0) return;
    canvas
      ..save()
      ..clipRect(c.frame.priceRect);
    for (final d in drawings.visible()) {
      drawings.geometry(d, c).paint(canvas, _look(d));
    }
    final preview = drawings.previewDrawing(c);
    if (preview != null) {
      toolFor(preview.body)
          .layout(preview.body, c, null)
          .paint(canvas, _look(preview));
    }
    final sel = drawings.dragging ?? drawings.selected;
    if (sel != null && !sel.hidden && !drawings.hideAll) {
      final g = drawings.geometry(sel, c);
      final color = theme.color(sel.style.color);
      final r = theme.handleSize / 2;
      final ring = Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2;
      final fill = Paint()..color = theme.background;
      for (final h in g.handles) {
        canvas
          ..drawCircle(h, r, fill)
          ..drawCircle(h, r, ring);
      }
      for (final m in g.markers) {
        canvas.drawCircle(m, r / 2, Paint()..color = color);
      }
      if (sel.locked && g.handles.isNotEmpty) {
        canvas.drawCircle(g.handles.first, r / 3, Paint()..color = color);
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_DrawingPainter old) =>
      old.theme != theme ||
      old.scaler != scaler ||
      old.chart != chart ||
      old.drawings != drawings;

  @override
  bool? hitTest(Offset position) => false;
}
