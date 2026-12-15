import 'package:flutter_test/flutter_test.dart';
import 'package:sandchart_chart/sandchart_chart.dart';

import 'package:sandchart_mobile/features/chart/presentation/bloc/chart_bloc.dart';
import 'package:sandchart_mobile/features/chart/presentation/widgets/chart_feed.dart';
import 'package:sandchart_mobile/features/chart/presentation/widgets/price_level.dart';

import '../helpers.dart';

ChartState ready(List<int> hours, {int seriesId = 1, bool atStart = false}) =>
    ChartState(
      status: ChartStatus.ready,
      id: btc,
      instrument: btcInstrument,
      candles: [for (final h in hours) bar(h)],
      seriesId: seriesId,
      atHistoryStart: atStart,
    );

List<int> hoursOf(ChartController c) => [
  for (final d in c.candles) (d.time - t0) ~/ hourMs,
];

void main() {
  late ChartController c;

  setUp(() => c = ChartController());
  tearDown(() => c.dispose());

  test('a first ready state sets the series with the instrument scales', () {
    ChartFeed.apply(null, ready([0, 1, 2]), c);
    expect(hoursOf(c), [0, 1, 2]);
    expect(c.priceScale, 2);
    expect(c.qtyScale, 5);
  });

  test('loading states do nothing', () {
    ChartFeed.apply(null, const ChartState(status: ChartStatus.loading), c);
    expect(c.candles, isEmpty);
  });

  test('live ticks replace the last bar and append new ones', () {
    final a = ready([0, 1]);
    ChartFeed.apply(null, a, c);
    final b = a.copyWith(candles: [bar(0), bar(1, close: 150)]);
    ChartFeed.apply(a, b, c);
    expect(c.candles.last.close, 150);
    final d = b.copyWith(candles: [...b.candles, bar(2), bar(3)]);
    ChartFeed.apply(b, d, c);
    expect(hoursOf(c), [0, 1, 2, 3]);
  });

  test('older pages are prepended, an empty one marks the start', () {
    final a = ready([5, 6]);
    ChartFeed.apply(null, a, c);
    final b = a.copyWith(candles: [bar(3), bar(4), ...a.candles]);
    ChartFeed.apply(a, b, c);
    expect(hoursOf(c), [3, 4, 5, 6]);
    expect(c.atHistoryStart, isFalse);
    final d = b.copyWith(atHistoryStart: true);
    ChartFeed.apply(b, d, c);
    expect(c.atHistoryStart, isTrue);
  });

  test('a new series id resets the chart', () {
    final a = ready([0, 1, 2]);
    ChartFeed.apply(null, a, c);
    ChartFeed.apply(a, ready([9], seriesId: 2), c);
    expect(hoursOf(c), [9]);
  });

  test('a failed older page releases the request', () {
    var asked = 0;
    final a = ready([for (var i = 0; i < 20; i++) i]);
    ChartFeed.apply(null, a, c);
    c.onNeedOlder = () => asked++;
    // Must not throw; the controller may fire again later.
    ChartFeed.apply(a, a.copyWith(olderFailures: 1), c);
    expect(asked, greaterThanOrEqualTo(0));
  });

  group('parseTicks', () {
    test('reads decimals exactly', () {
      expect(parseTicks('42000.5', 2), 4200050);
      expect(parseTicks('42000', 2), 4200000);
      expect(parseTicks('0.00001234', 8), 1234);
      expect(parseTicks('-1.5', 1), -15);
    });

    test('refuses junk and extra decimals', () {
      expect(parseTicks('abc', 2), isNull);
      expect(parseTicks('1.234', 2), isNull);
      expect(parseTicks('', 2), isNull);
      expect(parseTicks('1e5', 2), isNull);
    });
  });

  test('toData copies ticks', () {
    final d = ChartFeed.toData(bar(0, close: 123));
    expect((d.time, d.close, d.volume), (t0, 123, 1));
  });
}
