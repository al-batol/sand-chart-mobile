import 'dart:math' as math;
import 'dart:ui';

import 'package:sandchart_chart/src/drawings/coords.dart';
import 'package:sandchart_chart/src/drawings/model.dart';

// Pure geometry for drawings: distances for hit tests, line clipping, path
// simplification, line levels and the magnet. Ported from upstream
// `drawings/geometry.ts`, `magnet.ts` and `alertLevel.ts`.

/// Distance from [p] to the line through [a] and [b], cut at a unless
/// [extendA] and at b unless [extendB]: a segment, a ray or a full line.
double distToLine(
  Offset p,
  Offset a,
  Offset b, {
  bool extendA = false,
  bool extendB = false,
}) {
  final d = b - a;
  final len2 = d.dx * d.dx + d.dy * d.dy;
  var u = len2 == 0
      ? 0.0
      : ((p.dx - a.dx) * d.dx + (p.dy - a.dy) * d.dy) / len2;
  if (!extendA && u < 0) u = 0;
  if (!extendB && u > 1) u = 1;
  return (p - (a + d * u)).distance;
}

double distToSegment(Offset p, Offset a, Offset b) => distToLine(p, a, b);

/// The part of the line a-b (extended past a and/or b) inside `[0, w] x [0, h]`
/// as two points; null when none of it is, or an extended line has no
/// direction. Liang–Barsky.
(Offset, Offset)? clipLine(
  Offset a,
  Offset b,
  double w,
  double h, {
  bool extendA = false,
  bool extendB = false,
}) {
  final dx = b.dx - a.dx;
  final dy = b.dy - a.dy;
  if (dx == 0 && dy == 0 && (extendA || extendB)) return null;
  var t0 = extendA ? double.negativeInfinity : 0.0;
  var t1 = extendB ? double.infinity : 1.0;
  for (final (p, q) in [
    (-dx, a.dx),
    (dx, w - a.dx),
    (-dy, a.dy),
    (dy, h - a.dy),
  ]) {
    if (p == 0) {
      if (q < 0) return null;
      continue;
    }
    final r = q / p;
    if (p < 0) {
      if (r > t1) return null;
      if (r > t0) t0 = r;
    } else {
      if (r < t0) return null;
      if (r < t1) t1 = r;
    }
  }
  if (!t0.isFinite || !t1.isFinite) return null;
  return (
    Offset(a.dx + t0 * dx, a.dy + t0 * dy),
    Offset(a.dx + t1 * dx, a.dy + t1 * dy),
  );
}

/// Indices Douglas–Peucker keeps of the path with tolerance [epsilon] px,
/// ascending; always the first and the last.
List<int> douglasPeucker(List<Offset> pts, double epsilon) {
  final n = pts.length;
  if (n <= 2) return [for (var i = 0; i < n; i++) i];
  final keep = List<bool>.filled(n, false);
  keep[0] = true;
  keep[n - 1] = true;
  final stack = <int>[0, n - 1];
  while (stack.isNotEmpty) {
    final last = stack.removeLast();
    final first = stack.removeLast();
    var worst = -1;
    var worstD = epsilon;
    for (var i = first + 1; i < last; i++) {
      final d = distToSegment(pts[i], pts[first], pts[last]);
      if (d > worstD) {
        worstD = d;
        worst = i;
      }
    }
    if (worst < 0) continue;
    keep[worst] = true;
    stack.addAll([first, worst, worst, last]);
  }
  return [
    for (var i = 0; i < n; i++)
      if (keep[i]) i,
  ];
}

/// Douglas–Peucker with the tolerance doubled until at most [limit] points
/// are left.
List<int> simplifyToLimit(List<Offset> pts, int limit, [double epsilon = 1]) {
  var e = epsilon;
  var kept = douglasPeucker(pts, e);
  while (kept.length > limit) {
    e *= 2;
    kept = douglasPeucker(pts, e);
  }
  return kept;
}

/// Whether [p] lies inside the triangle [a] [b] [c].
bool inTriangle(Offset p, Offset a, Offset b, Offset c) {
  double side(Offset u, Offset v) =>
      (v.dx - u.dx) * (p.dy - u.dy) - (v.dy - u.dy) * (p.dx - u.dx);
  final d0 = side(a, b);
  final d1 = side(b, c);
  final d2 = side(c, a);
  return (d0 >= 0 && d1 >= 0 && d2 >= 0) || (d0 <= 0 && d1 <= 0 && d2 <= 0);
}

/// A sloped line level: what a line alert watches and where a trend line is
/// drawn.
class LineLevel {
  const LineLevel(
    this.a,
    this.b, {
    this.extendLeft = false,
    this.extendRight = false,
    this.log = false,
  });

  final Anchor a;
  final Anchor b;
  final bool extendLeft;
  final bool extendRight;
  final bool log;

  /// The level at [t] before rounding; null off the line.
  double? valueAt(num t) {
    final (first, last) = a.t <= b.t ? (a, b) : (b, a);
    if (first.t == last.t ||
        (t < first.t && !extendLeft) ||
        (t > last.t && !extendRight)) {
      return null;
    }
    if (log) {
      final v = logValue(first.p, last.p, t - first.t, last.t - first.t);
      return v != null && v >= 1 && v <= maxTicks ? v : null;
    }
    final v = first.p + (last.p - first.p) * (t - first.t) / (last.t - first.t);
    return v.abs() <= maxTicks ? v : null;
  }
}

/// ln(2^53): a power past it leaves the safe integer range.
const double _lnSafeMax = 36.7368005696771;

/// `p0 * (p1 / p0)^(num / den)`; null for a price of zero or less.
double? logValue(num p0, num p1, num num_, num den) {
  if (p0 <= 0 || p1 <= 0) return null;
  final e = num_ / den * math.log(p1 / p0);
  if (e.isNaN || e.abs() > _lnSafeMax) return null;
  return p0 * math.exp(e);
}

/// The anchors of a channel's parallel through [c] at the times of [a] and
/// [b]; on a log channel its width is a price ratio. Null when the base line
/// has one time or the result is off the range (upstream `channelParallel`).
(Anchor, Anchor)? channelParallel(Anchor a, Anchor b, Anchor c, bool log) {
  if (a.t == b.t) return null;
  if (!log) {
    final base = LineLevel(
      a,
      b,
      extendLeft: true,
      extendRight: true,
    ).valueAt(c.t);
    if (base == null) return null;
    final d = c.p - _roundHalfAway(base);
    final pa = a.p + d;
    final pb = b.p + d;
    if (pa.abs() > maxTicks || pb.abs() > maxTicks) return null;
    return (Anchor(a.t, pa), Anchor(b.t, pb));
  }
  if (c.p <= 0) return null;
  final base = logValue(a.p, b.p, c.t - a.t, b.t - a.t);
  if (base == null) return null;
  final r = c.p / base;
  final pa = a.p * r;
  final pb = b.p * r;
  if (pa < 1 || pb < 1 || pa > maxTicks || pb > maxTicks) return null;
  return (Anchor(a.t, _roundHalfAway(pa)), Anchor(b.t, _roundHalfAway(pb)));
}

int _roundHalfAway(double v) =>
    v < 0 ? -((-v) + 0.5).floor() : (v + 0.5).floor();

/// A line on screen, drawn where its level is: [seg] when it is straight on
/// this chart, else [runs], polylines along the level.
class TickLine {
  TickLine._(this.a, this.b, this.extA, this.extB, this._yAt);

  /// The anchors on screen.
  final Offset a;
  final Offset b;

  /// Whether it runs on past a, and past b.
  final bool extA;
  final bool extB;
  final double? Function(double x) _yAt;

  (Offset, Offset)? seg;
  List<List<Offset>>? runs;

  bool get visible => seg != null || runs != null;

  /// The line's y at [x]; null where it has none.
  double? yAt(double x) => _yAt(x);

  /// Distance from [p]; infinity when it is not on screen.
  double dist(Offset p) {
    if (seg != null) return distToLine(p, a, b, extendA: extA, extendB: extB);
    var d = double.infinity;
    for (final r in runs ?? const <List<Offset>>[]) {
      for (var i = 1; i < r.length; i++) {
        d = math.min(d, distToSegment(p, r[i - 1], r[i]));
      }
    }
    return d;
  }

  /// Adds the visible part to [path].
  void trace(Path path) {
    if (seg case (final p0, final p1)) {
      path
        ..moveTo(p0.dx, p0.dy)
        ..lineTo(p1.dx, p1.dy);
    }
    for (final r in runs ?? const <List<Offset>>[]) {
      path.moveTo(r.first.dx, r.first.dy);
      for (final q in r.skip(1)) {
        path.lineTo(q.dx, q.dy);
      }
    }
  }

  /// The visible points, in order, for a band fill.
  List<Offset> get points => [
    if (seg case (final p0, final p1)) ...[p0, p1],
    for (final r in runs ?? const <List<Offset>>[]) ...r,
  ];
}

const double _tickLinePx = 2;
const double _farY = 100000;

/// [level] on screen: a straight segment when the line's mode matches the
/// price scale and no gap or calendar step bends it; else a polyline along
/// the level, a point every 2 px and on each anchor.
TickLine tickLine(LineLevel level, DrawingCoords c) {
  final la = level.a;
  final lb = level.b;
  final (extA, extB) = la.t <= lb.t
      ? (level.extendLeft, level.extendRight)
      : (level.extendRight, level.extendLeft);
  final a = Offset(c.x(la.t), c.y(la.p));
  final b = Offset(c.x(lb.t), c.y(lb.p));
  double? yAt(double x) {
    final p = level.valueAt(c.timeAt(c.frame.xToIndex(x)));
    return p == null ? null : c.y(p).clamp(-_farY, _farY);
  }

  final line = TickLine._(a, b, extA, extB, yAt);
  final xl = math
      .max(0, level.extendLeft ? double.negativeInfinity : math.min(a.dx, b.dx))
      .toDouble();
  final xr = math.min(
    c.plotW,
    level.extendRight ? double.infinity : math.max(a.dx, b.dx),
  );
  if (!(xl <= xr) || a.dx == b.dx || c.count == 0) {
    if (a.dx == b.dx &&
        a.dy != b.dy &&
        !level.extendLeft &&
        !level.extendRight) {
      line.seg = clipLine(a, b, c.plotW, c.priceH);
    }
    return line;
  }
  final t0 = [la.t, lb.t, c.t(xl)].reduce(math.min);
  final t1 = [la.t, lb.t, c.t(xr)].reduce(math.max);
  if (la.p == lb.p || (level.log == c.logScale && c.steady(t0, t1))) {
    line.seg = clipLine(a, b, c.plotW, c.priceH, extendA: extA, extendB: extB);
    return line;
  }
  final xs = <double>[];
  for (var x = xl; x < xr; x += _tickLinePx) {
    xs.add(x);
  }
  xs.add(xr);
  for (final x in [a.dx, b.dx]) {
    if (x > xl && x < xr) xs.add(x);
  }
  xs.sort();
  final runs = <List<Offset>>[];
  var run = <Offset>[];
  for (final x in xs) {
    final y = yAt(x);
    if (y == null) {
      if (run.length > 1) runs.add(run);
      run = [];
    } else {
      run.add(Offset(x, y));
    }
  }
  if (run.length > 1) runs.add(run);
  line.runs = runs.isEmpty ? null : runs;
  return line;
}

/// How close (logical px, vertically) a bar price must be for the magnet.
/// Larger than desktop's 8 px: a finger is less precise than a mouse.
const double magnetRadius = 16;

/// The anchor a point snaps to: the open time and the open, high, low or
/// close of the bar under it, whichever is nearest on screen, within
/// [radius]; null when none is that close.
Anchor? snapToBar(DrawingCoords c, Offset at, {double radius = magnetRadius}) {
  final ohlc = c.ohlc;
  final i = c.barAt(at.dx);
  if (ohlc == null || i < 0) return null;
  final (o, h, l, cl) = ohlc(i);
  var best = o;
  var bestD = double.infinity;
  for (final p in [o, h, l, cl]) {
    final d = (c.y(p) - at.dy).abs();
    if (d < bestD) {
      bestD = d;
      best = p;
    }
  }
  if (bestD > radius) return null;
  return Anchor(c.timeAt(i.toDouble()).round(), best.round());
}
