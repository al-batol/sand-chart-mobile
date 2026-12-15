import 'package:flutter_test/flutter_test.dart';
import 'package:sandchart_chart/sandchart_chart.dart';

// Ported from upstream app/ui/src/chart/scale.test.ts; expected values by hand.
void main() {
  group('PriceScale', () {
    test('maps linear prices top-down', () {
      final s = PriceScale(100, 200, 500);
      expect(s.toY(200), 0);
      expect(s.toY(100), 500);
      expect(s.toY(150), 250);
    });

    test('log scale round-trips', () {
      final s = PriceScale(1234, 98000000, 731, PriceScaleMode.log);
      for (final p in [1234.0, 5000.0, 77777.0, 1000000.0, 98000000.0]) {
        final back = s.fromY(s.toY(p));
        expect((back - p).abs() / p, lessThan(1e-9));
      }
    });

    test('linear scale round-trips', () {
      final s = PriceScale(10, 90, 400);
      expect(s.fromY(s.toY(37)), closeTo(37, 1e-9));
    });

    test('ticks are nice numbers inside the range', () {
      expect(PriceScale(103, 497, 400).ticks(6), [200, 300, 400]);
    });

    test('log ticks stay in range and ascend', () {
      final t = PriceScale(100, 100000, 400, PriceScaleMode.log).ticks(8);
      expect(t.length, greaterThan(1));
      expect(t.length, lessThanOrEqualTo(8));
      for (var i = 0; i < t.length; i++) {
        expect(t[i], inInclusiveRange(100, 100000));
        if (i > 0) expect(t[i], greaterThan(t[i - 1]));
      }
    });

    test('a flat range maps to the middle and has no ticks', () {
      final s = PriceScale(50, 50, 200);
      expect(s.toY(50), 100);
      expect(s.ticks(5), isEmpty);
    });
  });

  group('log mode edge cases', () {
    test('stays finite and monotonic with min 0 and min -5', () {
      for (final min in [0.0, -5.0]) {
        final s = PriceScale(min, 100, 400, PriceScaleMode.log);
        final ys = [1.0, 5.0, 50.0, 100.0].map(s.toY).toList();
        for (final y in ys) {
          expect(y.isFinite, isTrue);
        }
        for (var i = 1; i < ys.length; i++) {
          expect(ys[i], lessThan(ys[i - 1]));
        }
        expect(s.toY(0).isFinite, isTrue);
        expect(s.fromY(200).isFinite, isTrue);
      }
    });

    test('autoscale lower bound stays >= 1 in log mode', () {
      final (lo, hi) = autoscale(
        [1, 2],
        [3, 100],
        0,
        1,
        mode: PriceScaleMode.log,
      );
      expect(lo, greaterThanOrEqualTo(1));
      expect(hi, greaterThan(100));
      expect(
        autoscale([0], [0], 0, 0, mode: PriceScaleMode.log).$1,
        greaterThanOrEqualTo(1),
      );
    });

    test('narrow log range still returns >= 2 ticks', () {
      final t = PriceScale(120, 180, 400, PriceScaleMode.log).ticks(8);
      expect(t.length, greaterThanOrEqualTo(2));
    });
  });

  group('autoscale', () {
    test('pads 8%', () {
      // Bars 1..2: lows 20, 5 -> 5; highs 120, 105 -> 120; span 115.
      final (lo, hi) = autoscale([10, 20, 5, 30], [110, 120, 105, 130], 1, 2);
      expect(lo, closeTo(5 - 115 * 0.08, 1e-9));
      expect(hi, closeTo(120 + 115 * 0.08, 1e-9));
    });

    test('handles a flat range', () {
      final (lo, hi) = autoscale([50], [50], 0, 0);
      expect(lo, lessThan(50));
      expect(hi, greaterThan(50));
    });

    test('widens to include an extra range and ignores null', () {
      final lows = [100.0, 110.0];
      final highs = [120.0, 130.0];
      expect(autoscale(lows, highs, 0, 1, padding: 0, extra: (90, 150)), (
        90.0,
        150.0,
      ));
      expect(autoscale(lows, highs, 0, 1, padding: 0), (100.0, 130.0));
      expect(autoscale([], [], 0, -1, padding: 0, extra: (1, 2)), (1.0, 2.0));
    });

    test('no bars and no extra gives 0..1', () {
      expect(autoscale([], [], 0, -1), (0.0, 1.0));
    });
  });
}
