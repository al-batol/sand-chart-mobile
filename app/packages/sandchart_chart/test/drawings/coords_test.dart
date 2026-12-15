import 'package:flutter_test/flutter_test.dart';
import 'package:sandchart_chart/sandchart_chart.dart';

import 'coords_helper.dart';

void main() {
  test('a bar open time is a whole index; between bars it is linear', () {
    final c = testCoords();
    expect(c.index(5 * hour), 5);
    expect(c.index(5 * hour + hour / 4), 5.25);
    expect(c.timeAt(5.25), 5 * hour + hour / 4);
  });

  test('a gap in the bars counts as one bar', () {
    // Bars at 0, 1h, then 10h, 11h: the gap from 1h to 10h is one slot.
    final c = testCoords(times: [0, hour, 10 * hour, 11 * hour]);
    expect(c.index(10 * hour), 2);
    expect(c.index(hour + 4.5 * hour), 1.5);
    expect(c.timeAt(1.5), 5.5 * hour);
  });

  test('time extrapolates by the step past both ends', () {
    final c = testCoords(n: 10);
    expect(c.index(-2 * hour), -2);
    expect(c.index(12 * hour), 12);
    expect(c.timeAt(-2), -2 * hour);
    expect(c.timeAt(12.5), 12.5 * hour);
  });

  test('month steps follow the calendar', () {
    final jan = DateTime.utc(2026).millisecondsSinceEpoch;
    final feb = DateTime.utc(2026, 2).millisecondsSinceEpoch;
    final mar = DateTime.utc(2026, 3).millisecondsSinceEpoch;
    final apr = DateTime.utc(2026, 4).millisecondsSinceEpoch;
    final c = testCoords(times: [jan, feb], step: const BarStep.month());
    expect(c.index(mar), 2);
    expect(c.index(apr), 3);
    expect(c.timeAt(3), apr);
    // Half of March (31 days) past February's bar.
    expect(c.index(mar + 31 * 12 * hour), closeTo(2.5, 1e-9));
    expect(
      addSteps(
        DateTime.utc(2026, 1, 31).millisecondsSinceEpoch,
        1,
        const BarStep.month(),
      ),
      DateTime.utc(2026, 2, 28).millisecondsSinceEpoch,
    );
  });

  test('x, y and back go through the frame', () {
    final c = testCoords();
    // Bar i at x = 10 i + 10; price p at y = (1000 - p) * 0.4.
    expect(c.x(5 * hour), 60);
    expect(c.y(500), 200);
    expect(c.t(60), 5 * hour);
    expect(c.p(200), 500);
    expect(c.anchorAt(65, 100), const Anchor(5 * hour + hour ~/ 2, 750));
    expect(c.barAt(64), 5);
    expect(c.barAt(-50), -1);
  });

  test('prices from a row are whole ticks within the engine range', () {
    final c = testCoords(min: -maxTicks * 2.0, max: maxTicks * 2.0);
    expect(c.p(0), maxTicks);
    expect(c.p(400), -maxTicks);
    final log = testCoords(mode: PriceScaleMode.log, min: 1, max: 1000);
    expect(log.p(400), 1);
  });

  test('steady holds without gaps on a fixed step only', () {
    expect(testCoords().steady(0, 20 * hour), isTrue);
    final gappy = testCoords(times: [0, hour, 10 * hour, 11 * hour]);
    expect(gappy.steady(0, 11 * hour), isFalse);
    expect(gappy.steady(10 * hour, 11 * hour), isTrue);
    expect(testCoords(step: const BarStep.month()).steady(0, hour), isFalse);
  });
}
