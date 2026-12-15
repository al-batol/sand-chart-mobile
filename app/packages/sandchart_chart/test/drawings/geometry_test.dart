import 'package:flutter_test/flutter_test.dart';
import 'package:sandchart_chart/sandchart_chart.dart';

import 'coords_helper.dart';

void main() {
  group('distances', () {
    test('segment, ray and line', () {
      const a = Offset.zero;
      const b = Offset(10, 0);
      expect(distToLine(const Offset(5, 3), a, b), 3);
      expect(distToLine(const Offset(13, 4), a, b), 5);
      expect(distToLine(const Offset(13, 4), a, b, extendB: true), 4);
      expect(distToLine(const Offset(-3, 4), a, b, extendA: true), 4);
      expect(distToLine(const Offset(3, 4), a, a), 5);
    });

    test('point in triangle', () {
      const a = Offset.zero;
      const b = Offset(10, 0);
      const c = Offset(0, 10);
      expect(inTriangle(const Offset(2, 2), a, b, c), isTrue);
      expect(inTriangle(const Offset(8, 8), a, b, c), isFalse);
    });
  });

  group('clipLine', () {
    test('cuts a segment to the box', () {
      final r = clipLine(const Offset(-10, 5), const Offset(10, 5), 8, 8)!;
      expect(r.$1, const Offset(0, 5));
      expect(r.$2, const Offset(8, 5));
    });

    test('extends a ray to the edge', () {
      final r = clipLine(
        const Offset(1, 1),
        const Offset(2, 2),
        8,
        8,
        extendB: true,
      )!;
      expect(r.$2, const Offset(8, 8));
      expect(r.$1, const Offset(1, 1));
    });

    test('null when outside or without direction', () {
      expect(
        clipLine(const Offset(-5, -5), const Offset(-1, -1), 8, 8),
        isNull,
      );
      expect(
        clipLine(const Offset(1, 1), const Offset(1, 1), 8, 8, extendB: true),
        isNull,
      );
    });
  });

  test('Douglas-Peucker keeps the corners and stays under the limit', () {
    final pts = [
      for (var i = 0; i <= 10; i++) Offset(i.toDouble(), 0),
      for (var i = 1; i <= 10; i++) Offset(10, i.toDouble()),
    ];
    expect(douglasPeucker(pts, 0.5), [0, 10, 20]);
    final wiggle = [
      for (var i = 0; i < 2000; i++) Offset(i.toDouble(), (i % 7).toDouble()),
    ];
    final kept = simplifyToLimit(wiggle, 500);
    expect(kept.length, lessThanOrEqualTo(500));
    expect(kept.first, 0);
    expect(kept.last, 1999);
  });

  group('line levels', () {
    test('linear, cut at the anchors unless extended', () {
      const l = LineLevel(Anchor(0, 100), Anchor(10, 200));
      expect(l.valueAt(5), 150);
      expect(l.valueAt(11), isNull);
      const r = LineLevel(Anchor(0, 100), Anchor(10, 200), extendRight: true);
      expect(r.valueAt(20), 300);
      expect(const LineLevel(Anchor(1, 1), Anchor(1, 2)).valueAt(1), isNull);
    });

    test('log goes by the price ratio', () {
      const l = LineLevel(Anchor(0, 100), Anchor(10, 400), log: true);
      expect(l.valueAt(5), closeTo(200, 1e-9));
      expect(
        const LineLevel(Anchor(0, 0), Anchor(10, 400), log: true).valueAt(5),
        isNull,
      );
    });

    test('a channel parallel keeps its offset, or its ratio on log', () {
      final p = channelParallel(
        const Anchor(0, 100),
        const Anchor(10, 200),
        const Anchor(5, 180),
        false,
      )!;
      expect(p, (const Anchor(0, 130), const Anchor(10, 230)));
      final q = channelParallel(
        const Anchor(0, 100),
        const Anchor(10, 400),
        const Anchor(5, 400),
        true,
      )!;
      expect(q, (const Anchor(0, 200), const Anchor(10, 800)));
      expect(
        channelParallel(
          const Anchor(1, 1),
          const Anchor(1, 2),
          const Anchor(3, 3),
          false,
        ),
        isNull,
      );
    });
  });

  group('tickLine', () {
    test('straight on a matching scale without gaps', () {
      final c = testCoords();
      final l = tickLine(
        const LineLevel(Anchor(10 * hour, 500), Anchor(20 * hour, 750)),
        c,
      );
      expect(l.seg, isNotNull);
      expect(l.runs, isNull);
      expect(l.a, const Offset(110, 200));
      expect(l.b, const Offset(210, 100));
      expect(l.dist(const Offset(160, 150)), closeTo(0, 1e-9));
    });

    test('a log line on a linear scale curves along its level', () {
      final c = testCoords();
      final l = tickLine(
        const LineLevel(
          Anchor(10 * hour, 100),
          Anchor(20 * hour, 900),
          log: true,
        ),
        c,
      );
      expect(l.seg, isNull);
      expect(l.runs, isNotNull);
      // Halfway in time the level is the geometric mean, 300.
      expect(l.yAt(160), closeTo((1000 - 300) * 0.4, 0.5));
    });

    test('an extended flat line runs from edge to edge', () {
      final l = tickLine(
        const LineLevel(
          Anchor(10 * hour, 500),
          Anchor(20 * hour, 500),
          extendLeft: true,
          extendRight: true,
        ),
        testCoords(),
      );
      final (p0, p1) = l.seg!;
      expect(p0.dx, closeTo(0, 1e-9));
      expect(p0.dy, closeTo(200, 1e-9));
      expect(p1.dx, closeTo(800, 1e-9));
    });
  });

  test('the magnet snaps to the nearest price of the bar under the finger', () {
    final c = testCoords();
    // Bar 10 at x = 110: open 410, high 610, low 310, close 510.
    expect(snapToBar(c, Offset(110, c.y(605))), const Anchor(10 * hour, 610));
    expect(snapToBar(c, Offset(112, c.y(800))), isNull);
    expect(snapToBar(c, const Offset(-200, 100)), isNull);
  });
}
