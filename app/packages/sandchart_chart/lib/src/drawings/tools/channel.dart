import 'dart:math' as math;
import 'dart:ui';

import 'package:sandchart_chart/src/drawings/coords.dart';
import 'package:sandchart_chart/src/drawings/geometry.dart';
import 'package:sandchart_chart/src/drawings/model.dart';
import 'package:sandchart_chart/src/drawings/tool_def.dart';

LineLevel _lineOf(ChannelBody body, Anchor a, Anchor b) => LineLevel(
  a,
  b,
  extendLeft: body.extendLeft,
  extendRight: body.extendRight,
  log: body.log,
);

/// The parallel's anchors; the base line's while it is placed (c on the
/// base) or when it does not fit.
(Anchor, Anchor) _parallel(ChannelBody body) =>
    channelParallel(body.a, body.b, body.c, body.log) ?? (body.a, body.b);

/// The base moved to a-b; the parallel keeps its offset (on a log channel
/// its ratio).
ChannelBody _withBase(ChannelBody body, Anchor a, Anchor b) {
  if (a.t == b.t) return body;
  double? along(Anchor x, Anchor y) => LineLevel(
    x,
    y,
    extendLeft: true,
    extendRight: true,
    log: body.log,
  ).valueAt(body.c.t);
  final now = along(body.a, body.b);
  final next = along(a, b);
  if (now == null || next == null) return body;
  final p = (body.log ? next * body.c.p / now : next + body.c.p - now).round();
  return body.copyWith(a: a, b: b, c: Anchor(body.c.t, p));
}

class ChannelGeom extends ToolGeom {
  ChannelGeom(this.base, this.par, this.mid);

  final TickLine base;
  final TickLine par;
  final TickLine? mid;

  Path _band() {
    final fill = Path();
    if (base.runs != null || par.runs != null) {
      final fwd = base.points;
      final back = par.points.reversed.toList();
      if (fwd.isEmpty || back.isEmpty) return fill;
      fill.moveTo(fwd.first.dx, fwd.first.dy);
      for (final p in [...fwd.skip(1), ...back]) {
        fill.lineTo(p.dx, p.dy);
      }
      return fill..close();
    }
    const far = 1e6;
    final dx = base.b.dx - base.a.dx;
    final u0 = base.extA && dx != 0 ? -far / dx.abs() : 0.0;
    final u1 = base.extB && dx != 0 ? 1 + far / dx.abs() : 1.0;
    Offset at(TickLine l, double u) => l.a + (l.b - l.a) * u;
    final pts = [at(base, u0), at(base, u1), at(par, u1), at(par, u0)];
    fill.moveTo(pts.first.dx, pts.first.dy);
    for (final p in pts.skip(1)) {
      fill.lineTo(p.dx, p.dy);
    }
    return fill..close();
  }

  @override
  void paint(Canvas canvas, DrawLook look) {
    canvas.drawPath(
      _band(),
      Paint()..color = look.color.withValues(alpha: zoneFillOpacity),
    );
    final path = Path();
    base.trace(path);
    par.trace(path);
    strokePath(canvas, path, look);
    final m = mid;
    if (m != null && m.visible) {
      final midPath = Path();
      m.trace(midPath);
      canvas.drawPath(dashed(midPath, true, 1), look.stroke..strokeWidth = 1);
    }
  }

  bool _inside(Offset p) {
    final dx = base.b.dx - base.a.dx;
    if (dx == 0 || (!base.visible && !par.visible)) return false;
    final u = (p.dx - base.a.dx) / dx;
    if ((u < 0 && !base.extA) || (u > 1 && !base.extB)) return false;
    double? at(TickLine l) =>
        l.seg != null ? l.a.dy + u * (l.b.dy - l.a.dy) : l.yAt(p.dx);
    final y0 = at(base);
    final y1 = at(par);
    return y0 != null &&
        y1 != null &&
        p.dy >= math.min(y0, y1) &&
        p.dy <= math.max(y0, y1);
  }

  @override
  bool hitTest(Offset p, double tol) =>
      base.dist(p) <= tol || par.dist(p) <= tol || _inside(p);

  /// a, b, the parallel at a's time and at b's, and the middle of the base
  /// (the grip).
  @override
  List<Offset> get handles {
    final x = (base.a.dx + base.b.dx) / 2;
    final midY = (base.a.dy + base.b.dy) / 2;
    return [
      base.a,
      base.b,
      par.a,
      par.b,
      Offset(x, base.seg != null ? midY : base.yAt(x) ?? midY),
    ];
  }
}

/// Two parallel lines through a-b and c, tinted between, with a dashed
/// middle line.
class ChannelTool extends DrawingTool<ChannelBody> {
  const ChannelTool();

  @override
  ToolId get id => ToolId.channel;
  @override
  String get kind => 'channel';
  @override
  ToolGroup get group => ToolGroup.lines;
  @override
  int get clicks => 3;
  @override
  int? get grip => 4;

  /// While the second point is placed the parallel lies on the base line.
  @override
  ChannelBody create(List<Anchor> points, DrawingCoords c) {
    final a = points.first;
    final b = points.length > 1 ? points[1] : a;
    final third = points.length > 2 ? points[2] : b;
    return ChannelBody(a: a, b: b, c: third, log: c.logScale);
  }

  @override
  ToolGeom layout(ChannelBody body, DrawingCoords c, PositionOutcome? _) {
    final (pa, pb) = _parallel(body);
    final base = tickLine(_lineOf(body, body.a, body.b), c);
    final par = tickLine(_lineOf(body, pa, pb), c);
    final flat = pa.p == body.a.p && pb.p == body.b.p;
    int mean(int p, int q) =>
        (body.log ? math.sqrt(p.toDouble() * q) : (p + q) / 2).round();
    final mid = body.mid && !flat
        ? tickLine(
            _lineOf(
              body,
              Anchor(pa.t, mean(body.a.p, pa.p)),
              Anchor(pb.t, mean(body.b.p, pb.p)),
            ),
            c,
          )
        : null;
    return ChannelGeom(base, par, mid);
  }

  @override
  ChannelBody moveBy(ChannelBody body, Mover m) => body.copyWith(
    a: m.anchor(body.a),
    b: m.anchor(body.b),
    c: m.anchor(body.c),
  );

  /// An end of the base moves it and the parallel keeps its offset; a handle
  /// of the parallel changes only the offset.
  @override
  ChannelBody moveHandle(ChannelBody body, int index, Anchor a) {
    if (index == 0) return _withBase(body, a, body.b);
    if (index == 1) return _withBase(body, body.a, a);
    final end = index == 2 ? body.a : body.b;
    final c = Anchor(end.t, a.p);
    return c.p == end.p ? body : body.copyWith(c: c);
  }
}
