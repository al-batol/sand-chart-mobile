import 'dart:math' as math;
import 'dart:ui';

import 'package:sandchart_chart/src/drawings/coords.dart';
import 'package:sandchart_chart/src/drawings/model.dart';
import 'package:sandchart_chart/src/drawings/tool_def.dart';
import 'package:sandchart_chart/src/drawings/tools/lines.dart' show movePairEnd;
import 'package:sandchart_chart/src/format.dart';

// ---- Rectangle -------------------------------------------------------------

class RectGeom extends ToolGeom {
  RectGeom({
    required this.a,
    required this.b,
    required this.box,
    required this.extend,
  });

  final Offset a;
  final Offset b;

  /// On screen; its right is the plot edge when it runs on to the right.
  final Rect box;
  final bool extend;

  @override
  void paint(Canvas canvas, DrawLook look) {
    canvas.drawRect(
      box,
      Paint()..color = look.color.withValues(alpha: zoneFillOpacity),
    );
    final path = Path()
      ..moveTo(box.right, box.top)
      ..lineTo(box.left, box.top)
      ..lineTo(box.left, box.bottom)
      ..lineTo(box.right, box.bottom);
    if (!extend) path.close();
    strokePath(canvas, path, look);
  }

  @override
  bool hitTest(Offset p, double tol) => box.inflate(tol).contains(p);

  /// Corners a, (b.t, a.p), b, (a.t, b.p); then the middles of the edges at
  /// a's price, b's time, b's price and a's time (each moves its side).
  @override
  List<Offset> get handles {
    final mx = (a.dx + b.dx) / 2;
    final my = (a.dy + b.dy) / 2;
    return [
      a,
      Offset(b.dx, a.dy),
      b,
      Offset(a.dx, b.dy),
      Offset(mx, a.dy),
      Offset(b.dx, my),
      Offset(mx, b.dy),
      Offset(a.dx, my),
    ];
  }
}

/// A zone between two corners, tinted in its colour.
class RectTool extends DrawingTool<RectBody> {
  const RectTool();

  @override
  ToolId get id => ToolId.rect;
  @override
  String get kind => 'rect';
  @override
  ToolGroup get group => ToolGroup.zones;
  @override
  int get clicks => 2;

  @override
  RectBody create(List<Anchor> points, DrawingCoords c) => RectBody(
    a: points.first,
    b: points.length > 1 ? points[1] : points.first,
  );

  @override
  ToolGeom layout(RectBody body, DrawingCoords c, PositionOutcome? _) {
    final a = Offset(c.x(body.a.t), c.y(body.a.p));
    final b = Offset(c.x(body.b.t), c.y(body.b.p));
    final right = math.max(a.dx, b.dx);
    return RectGeom(
      a: a,
      b: b,
      box: Rect.fromLTRB(
        math.min(a.dx, b.dx),
        math.min(a.dy, b.dy),
        body.extendRight ? math.max(right, c.plotW) : right,
        math.max(a.dy, b.dy),
      ),
      extend: body.extendRight,
    );
  }

  @override
  RectBody moveBy(RectBody body, Mover m) =>
      body.copyWith(a: m.anchor(body.a), b: m.anchor(body.b));

  @override
  RectBody moveHandle(RectBody body, int index, Anchor at) {
    final a = body.a;
    final b = body.b;
    final (na, nb) = switch (index) {
      0 => (at, b),
      1 => (Anchor(a.t, at.p), Anchor(at.t, b.p)),
      2 => (a, at),
      3 => (Anchor(at.t, a.p), Anchor(b.t, at.p)),
      4 => (Anchor(a.t, at.p), b),
      5 => (a, Anchor(at.t, b.p)),
      6 => (a, Anchor(b.t, at.p)),
      7 => (Anchor(at.t, a.p), b),
      _ => (a, b),
    };
    if (na == nb) return body;
    return body.copyWith(a: na, b: nb);
  }
}

// ---- Fibonacci retracement -------------------------------------------------

/// Retracement levels 0..1 and two extensions; a new drawing stores these.
const List<double> fibLevels = [
  0,
  0.236,
  0.382,
  0.5,
  0.618,
  0.786,
  1,
  1.272,
  1.618,
];

/// Price of [level] in ticks: 0 at the end of the move (b), 1 at its start.
int fibPrice(FibBody body, double level) =>
    (body.b.p + (body.a.p - body.b.p) * level).round();

/// A level as upstream writes it: `0.618`, `1`.
String fibLevelLabel(double l) =>
    l == l.roundToDouble() ? l.toInt().toString() : l.toString();

class FibGeom extends ToolGeom {
  FibGeom({
    required this.a,
    required this.b,
    required this.ys,
    required this.labels,
  }) : left = math.min(a.dx, b.dx),
       right = math.max(a.dx, b.dx);

  final Offset a;
  final Offset b;
  final double left;
  final double right;

  /// y of each level, and its label "0.618  1234.50".
  final List<double> ys;
  final List<String> labels;

  static const double _pad = 4;
  static const double _gap = 2;

  @override
  void paint(Canvas canvas, DrawLook look) {
    final path = Path();
    for (final y in ys) {
      path
        ..moveTo(left, y)
        ..lineTo(right, y);
    }
    strokePath(canvas, path, look);
    final style = look.theme.labelStyle.copyWith(color: look.color);
    final x = math.max(left, 0) + _pad;
    for (var i = 0; i < ys.length; i++) {
      final tp = layoutText(labels[i], style, look.textScaler);
      final h = tp.height + 2;
      final top = ys[i] - _gap - h;
      pill(
        canvas,
        Rect.fromLTWH(x, top, tp.width + 2 * _pad, h),
        look.theme.background,
      );
      tp
        ..paint(canvas, Offset(x + _pad, top + 1))
        ..dispose();
    }
  }

  @override
  bool hitTest(Offset p, double tol) {
    if (p.dx < left - tol || p.dx > right + tol) return false;
    return ys.any((y) => (p.dy - y).abs() <= tol);
  }

  @override
  List<Offset> get handles => [a, b];
}

/// Fibonacci levels of a move, each a line between its two times.
class FibTool extends DrawingTool<FibBody> {
  const FibTool();

  @override
  ToolId get id => ToolId.fib;
  @override
  String get kind => 'fib';
  @override
  ToolGroup get group => ToolGroup.fib;
  @override
  int get clicks => 2;

  @override
  FibBody create(List<Anchor> points, DrawingCoords c) => FibBody(
    a: points.first,
    b: points.length > 1 ? points[1] : points.first,
    levels: fibLevels,
  );

  @override
  ToolGeom layout(FibBody body, DrawingCoords c, PositionOutcome? _) {
    final prices = [for (final l in body.levels) fibPrice(body, l)];
    return FibGeom(
      a: Offset(c.x(body.a.t), c.y(body.a.p)),
      b: Offset(c.x(body.b.t), c.y(body.b.p)),
      ys: [for (final p in prices) c.y(p)],
      labels: [
        for (var i = 0; i < prices.length; i++)
          '${fibLevelLabel(body.levels[i])}  ${formatTicks(prices[i], c.priceScale)}',
      ],
    );
  }

  @override
  FibBody moveBy(FibBody body, Mover m) =>
      body.copyWith(a: m.anchor(body.a), b: m.anchor(body.b));

  @override
  FibBody moveHandle(FibBody body, int index, Anchor a) {
    final pair = movePairEnd(body.a, body.b, index, a);
    return pair == null ? body : body.copyWith(a: pair.$1, b: pair.$2);
  }
}
