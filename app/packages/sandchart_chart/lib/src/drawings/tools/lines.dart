import 'dart:math' as math;
import 'dart:ui';

import 'package:sandchart_chart/src/drawings/coords.dart';
import 'package:sandchart_chart/src/drawings/geometry.dart';
import 'package:sandchart_chart/src/drawings/model.dart';
import 'package:sandchart_chart/src/drawings/tool_def.dart';

/// Moves the end [index] (0 = a, 1 = b) of a two-point body to [at]; null
/// when both ends would meet.
(Anchor, Anchor)? movePairEnd(Anchor a, Anchor b, int index, Anchor at) {
  final other = index == 0 ? b : a;
  if (at == other) return null;
  return index == 0 ? (at, b) : (a, at);
}

// ---- Trend line, ray, extended line ---------------------------------------

LineLevel trendLevel(TrendBody b) => LineLevel(
  b.a,
  b.b,
  extendLeft: b.extendLeft,
  extendRight: b.extendRight,
  log: b.log,
);

class TrendGeom extends ToolGeom {
  TrendGeom(this.line);

  final TickLine line;

  @override
  void paint(Canvas canvas, DrawLook look) {
    if (!line.visible) return;
    final path = Path();
    line.trace(path);
    strokePath(canvas, path, look);
  }

  @override
  bool hitTest(Offset p, double tol) => line.dist(p) <= tol;

  /// The ends, then the middle (the grip), on the line where it curves.
  @override
  List<Offset> get handles {
    final x = (line.a.dx + line.b.dx) / 2;
    final midY = (line.a.dy + line.b.dy) / 2;
    return [
      line.a,
      line.b,
      Offset(x, line.seg != null ? midY : line.yAt(x) ?? midY),
    ];
  }
}

/// A segment between two points; a ray or a line by its extend flags.
class TrendTool extends DrawingTool<TrendBody> {
  const TrendTool();

  @override
  ToolId get id => ToolId.trend;
  @override
  String get kind => 'trend';
  @override
  ToolGroup get group => ToolGroup.lines;
  @override
  int get clicks => 2;
  @override
  int? get grip => 2;

  /// A line drawn on the log scale is straight there: a log line.
  @override
  TrendBody create(List<Anchor> points, DrawingCoords c) => TrendBody(
    a: points.first,
    b: points.length > 1 ? points[1] : points.first,
    log: c.logScale,
  );

  @override
  ToolGeom layout(TrendBody body, DrawingCoords c, PositionOutcome? _) =>
      TrendGeom(tickLine(trendLevel(body), c));

  @override
  TrendBody moveBy(TrendBody body, Mover m) =>
      body.copyWith(a: m.anchor(body.a), b: m.anchor(body.b));

  @override
  TrendBody moveHandle(TrendBody body, int index, Anchor a) {
    final pair = movePairEnd(body.a, body.b, index, a);
    return pair == null ? body : body.copyWith(a: pair.$1, b: pair.$2);
  }
}

/// A trend line that runs on past its second point (leftwards when drawn so).
class RayTool extends TrendTool {
  const RayTool();

  @override
  ToolId get id => ToolId.ray;

  @override
  TrendBody create(List<Anchor> points, DrawingCoords c) {
    final body = super.create(points, c);
    final right = body.b.t >= body.a.t;
    return body.copyWith(extendLeft: !right, extendRight: right);
  }
}

/// A trend line that runs on past both points.
class ExtendedTool extends TrendTool {
  const ExtendedTool();

  @override
  ToolId get id => ToolId.extended;

  @override
  TrendBody create(List<Anchor> points, DrawingCoords c) =>
      super.create(points, c).copyWith(extendLeft: true, extendRight: true);
}

// ---- Horizontal line and ray, vertical line --------------------------------

/// A row on a device pixel (odd widths on its centre), so a flat line stays
/// sharp.
double crisp(double v, double width, double dpr) {
  final w = (width * dpr).round();
  return ((v * dpr).round() + (w.isOdd ? 0.5 : 0)) / dpr;
}

class HGeom extends ToolGeom {
  HGeom({required this.x, required this.y, required this.plotW, this.dpr = 1});

  /// Where it starts: 0 for a horizontal line, the anchor for a ray.
  final double x;
  final double y;
  final double plotW;
  final double dpr;

  @override
  void paint(Canvas canvas, DrawLook look) {
    if (x > plotW) return;
    final cy = crisp(y, look.width, dpr);
    strokePath(
      canvas,
      Path()
        ..moveTo(math.max(x, 0), cy)
        ..lineTo(plotW, cy),
      look,
    );
  }

  @override
  bool hitTest(Offset p, double tol) =>
      p.dx >= x - tol && p.dx <= plotW && (p.dy - y).abs() <= tol;

  @override
  List<Offset> get handles => [Offset(x <= 0 ? plotW / 2 : x, y)];
}

/// A level across the whole plot.
class HlineTool extends DrawingTool<HlineBody> {
  const HlineTool();

  @override
  ToolId get id => ToolId.hline;
  @override
  String get kind => 'hline';
  @override
  ToolGroup get group => ToolGroup.lines;
  @override
  int get clicks => 1;

  @override
  HlineBody create(List<Anchor> points, DrawingCoords c) =>
      HlineBody(points.first.p);

  @override
  ToolGeom layout(HlineBody body, DrawingCoords c, PositionOutcome? _) =>
      HGeom(x: double.negativeInfinity, y: c.y(body.p), plotW: c.plotW);

  @override
  HlineBody moveBy(HlineBody body, Mover m) => HlineBody(m.price(body.p));

  @override
  HlineBody moveHandle(HlineBody body, int index, Anchor a) => HlineBody(a.p);

  @override
  List<int> axisPrices(HlineBody body) => [body.p];
}

/// A level from a point on to the right edge.
class HrayTool extends DrawingTool<HrayBody> {
  const HrayTool();

  @override
  ToolId get id => ToolId.hray;
  @override
  String get kind => 'hray';
  @override
  ToolGroup get group => ToolGroup.lines;
  @override
  int get clicks => 1;

  @override
  HrayBody create(List<Anchor> points, DrawingCoords c) =>
      HrayBody(points.first);

  @override
  ToolGeom layout(HrayBody body, DrawingCoords c, PositionOutcome? _) =>
      HGeom(x: c.x(body.a.t), y: c.y(body.a.p), plotW: c.plotW);

  @override
  HrayBody moveBy(HrayBody body, Mover m) => HrayBody(m.anchor(body.a));

  @override
  HrayBody moveHandle(HrayBody body, int index, Anchor a) => HrayBody(a);

  @override
  List<int> axisPrices(HrayBody body) => [body.a.p];
}

class VGeom extends ToolGeom {
  VGeom({required this.x, required this.priceH});

  final double x;
  final double priceH;

  @override
  void paint(Canvas canvas, DrawLook look) {
    final cx = crisp(x, look.width, 1);
    strokePath(
      canvas,
      Path()
        ..moveTo(cx, 0)
        ..lineTo(cx, priceH),
      look,
    );
  }

  @override
  bool hitTest(Offset p, double tol) =>
      p.dy >= 0 && p.dy <= priceH && (p.dx - x).abs() <= tol;

  @override
  List<Offset> get handles => [Offset(x, priceH / 2)];
}

/// The open time of the bar under [t].
int barOpen(DrawingCoords c, int t) {
  final i = c.index(t);
  return i.isNaN ? t : c.timeAt(i.roundToDouble()).round();
}

/// A line across the price plot at one bar's open time.
class VlineTool extends DrawingTool<VlineBody> {
  const VlineTool();

  @override
  ToolId get id => ToolId.vline;
  @override
  String get kind => 'vline';
  @override
  ToolGroup get group => ToolGroup.lines;
  @override
  int get clicks => 1;

  @override
  VlineBody create(List<Anchor> points, DrawingCoords c) =>
      VlineBody(barOpen(c, points.first.t));

  @override
  ToolGeom layout(VlineBody body, DrawingCoords c, PositionOutcome? _) =>
      VGeom(x: c.x(body.t), priceH: c.priceH);

  @override
  VlineBody moveBy(VlineBody body, Mover m) =>
      VlineBody(m.anchor(Anchor(body.t, 1)).t);

  @override
  VlineBody moveHandle(VlineBody body, int index, Anchor a) => VlineBody(a.t);
}

// ---- Arrow -----------------------------------------------------------------

/// Length of an arrow's head along it, for a line [width] px wide.
double headLength(double width) => 6 + 2 * width;

class ArrowGeom extends ToolGeom {
  ArrowGeom(this.a, this.b);

  final Offset a;
  final Offset b;

  /// The head's corners (the tip first) for a line [width] px wide.
  (Offset, Offset, Offset)? head(double width) {
    final d = b - a;
    final len = d.distance;
    if (len == 0) return null;
    final u = d / len;
    final h = math.min(headLength(width), len);
    final base = b - u * h;
    final n = Offset(-u.dy, u.dx) * (h * 0.5);
    return (b, base + n, base - n);
  }

  double _width = 2;

  @override
  void paint(Canvas canvas, DrawLook look) {
    _width = look.width;
    final h = head(look.width);
    if (h == null) return;
    final base = (h.$2 + h.$3) / 2;
    strokePath(
      canvas,
      Path()
        ..moveTo(a.dx, a.dy)
        ..lineTo(base.dx, base.dy),
      look,
    );
    canvas.drawPath(
      Path()
        ..moveTo(h.$1.dx, h.$1.dy)
        ..lineTo(h.$2.dx, h.$2.dy)
        ..lineTo(h.$3.dx, h.$3.dy)
        ..close(),
      look.fill,
    );
  }

  @override
  bool hitTest(Offset p, double tol) {
    if (distToSegment(p, a, b) <= tol) return true;
    final h = head(_width);
    return h != null && inTriangle(p, h.$1, h.$2, h.$3);
  }

  /// The tail, the head, then the middle (the grip).
  @override
  List<Offset> get handles => [a, b, (a + b) / 2];
}

/// A line from a tail with a filled head at the tip.
class ArrowTool extends DrawingTool<ArrowBody> {
  const ArrowTool();

  @override
  ToolId get id => ToolId.arrow;
  @override
  String get kind => 'arrow';
  @override
  ToolGroup get group => ToolGroup.notes;
  @override
  int get clicks => 2;
  @override
  int? get grip => 2;

  @override
  ArrowBody create(List<Anchor> points, DrawingCoords c) => ArrowBody(
    a: points.first,
    b: points.length > 1 ? points[1] : points.first,
  );

  @override
  ToolGeom layout(ArrowBody body, DrawingCoords c, PositionOutcome? _) =>
      ArrowGeom(
        Offset(c.x(body.a.t), c.y(body.a.p)),
        Offset(c.x(body.b.t), c.y(body.b.p)),
      );

  @override
  ArrowBody moveBy(ArrowBody body, Mover m) =>
      ArrowBody(a: m.anchor(body.a), b: m.anchor(body.b));

  @override
  ArrowBody moveHandle(ArrowBody body, int index, Anchor a) {
    final pair = movePairEnd(body.a, body.b, index, a);
    return pair == null ? body : ArrowBody(a: pair.$1, b: pair.$2);
  }
}
