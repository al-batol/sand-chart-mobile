import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sandchart_chart/sandchart_chart.dart';

import 'package:sandchart_mobile/core/router/routes.dart';
import 'package:sandchart_mobile/features/chart/domain/entities/timeframe.dart';
import 'package:sandchart_mobile/features/replay/domain/entities/replay_command.dart';
import 'package:sandchart_mobile/features/replay/domain/entities/replay_snapshot.dart';
import 'package:sandchart_mobile/features/replay/domain/entities/replay_trading.dart';
import 'package:sandchart_mobile/features/replay/presentation/bloc/replay_bloc.dart';
import 'package:sandchart_mobile/features/replay/presentation/widgets/replay_controls.dart';
import 'package:sandchart_mobile/features/replay/presentation/widgets/replay_feed.dart';

import '../helpers.dart';

class _MockController extends Mock implements ChartController;

ReplayState _ready(ReplaySnapshot s) => ReplayState(
  status: ReplayStatus.ready,
  instrument: btcInstrument,
  session: s,
  bars: s.bars,
  trades: s.trades,
  seriesId: 1,
);

void main() {
  setUpAll(() => registerFallbackValue(ReplayFeed.toData(bar(0))));

  group('timeframes a replay can show', () {
    test('multiples of the base, the base itself, and months from days', () {
      expect(replayTimeframeBuilds(Timeframe.h4, Timeframe.h1), isTrue);
      expect(replayTimeframeBuilds(Timeframe.h1, Timeframe.h1), isTrue);
      expect(replayTimeframeBuilds(Timeframe.m15, Timeframe.h1), isFalse);
      expect(replayTimeframeBuilds(Timeframe.mn1, Timeframe.d1), isTrue);
      expect(replayTimeframeBuilds(Timeframe.mn1, Timeframe.w1), isFalse);
      expect(replayTimeframeBuilds(Timeframe.h1, Timeframe.mn1), isFalse);
    });

    test('3d never builds and a week needs its Monday on the grid', () {
      expect(replayTimeframeBuilds(Timeframe.d3, Timeframe.h1), isFalse);
      expect(replayTimeframeBuilds(Timeframe.w1, Timeframe.d1), isTrue);
      expect(replayTimeframeBuilds(Timeframe.w1, Timeframe.h8), isTrue);
      expect(replayTimeframeBuilds(Timeframe.d1, Timeframe.m5), isTrue);
    });
  });

  group('quick orders', () {
    test('a flat buy risks 1 % with a 1.5 % stop and a 2R take', () {
      // Close 10 000 ticks; stop 9 850, take 10 300; 1 % of 1 000 000 is
      // 10 000 → 10 000 / 150 = 66 units.
      final s = snapshot().copyWithClose(10000);
      final order = ReplayControls.quickOrder(_ready(s), OrderSide.buy)!;
      expect(order.stop, 9850);
      expect(order.take, 10300);
      expect(order.qty, 66);
    });

    test('the size never exceeds the free funds', () {
      // Free 1 000 000 at a close of 10: affordable 100 000 units.
      final s = snapshot().copyWithClose(10, free: 500);
      final order = ReplayControls.quickOrder(_ready(s), OrderSide.sell)!;
      expect(order.qty, 50);
      expect(order.stop, 11);
    });

    test('against the position it closes the whole quantity', () {
      final s = snapshot(
        position: const ReplayPosition(
          side: TradeSide.long,
          qty: 7,
          avgEntry: 100,
          stop: 90,
          risk: 70,
          unrealized: 0,
        ),
      );
      expect(
        ReplayControls.quickOrder(_ready(s), OrderSide.sell),
        const PlaceOrder(side: OrderSide.sell, type: OrderType.market, qty: 7),
      );
    });

    test('adding to the position sends no stop or take', () {
      final s = snapshot(
        position: const ReplayPosition(
          side: TradeSide.long,
          qty: 7,
          avgEntry: 100,
          stop: 90,
          risk: 70,
          unrealized: 0,
        ),
      );
      final order = ReplayControls.quickOrder(_ready(s), OrderSide.buy)!;
      expect((order.stop, order.take), (null, null));
    });

    test('no funds, no order', () {
      final s = snapshot().copyWithClose(100, free: 0);
      expect(ReplayControls.quickOrder(_ready(s), OrderSide.buy), isNull);
    });
  });

  group('feed', () {
    late _MockController c;

    setUp(() => c = _MockController());

    test('a new series replaces the bars', () {
      final cur = _ready(snapshot(current: 3));
      ReplayFeed.apply(null, cur, c);
      verify(() => c.setCandles(any())).called(1);
    });

    test('a step updates the forming bar and appends the new one', () {
      final prev = _ready(snapshot(current: 3));
      final s = snapshot(current: 4);
      final cur = prev.copyWith(
        session: s,
        bars: [...prev.bars.take(3), bar(3, close: 105), bar(4)],
      );
      ReplayFeed.apply(prev, cur, c);
      verify(() => c.updateLive(ReplayFeed.toData(bar(3, close: 105))))
          .called(1);
      verify(() => c.updateLive(ReplayFeed.toData(bar(4)))).called(1);
      verifyNever(
        () => c.setCandles(
          any(),
          priceScale: any(named: 'priceScale'),
          qtyScale: any(named: 'qtyScale'),
          atHistoryStart: any(named: 'atHistoryStart'),
        ),
      );
    });

    test('older picker bars go in front', () {
      final prev = _ready(snapshot(current: 3, from: 2));
      final cur = prev.copyWith(bars: [bar(0), bar(1), ...prev.bars]);
      ReplayFeed.apply(prev, cur, c);
      verify(
        () => c.prependCandles([
          ReplayFeed.toData(bar(0)),
          ReplayFeed.toData(bar(1)),
        ]),
      ).called(1);
    });
  });

  test('the replay route encodes the pair and keeps a source', () {
    expect(AppRoutes.replay('BTCUSDT', '1h'), '/replay/BTCUSDT/1h');
    expect(
      AppRoutes.replay('ETH/X', '4h', source: 'csv'),
      '/replay/ETH%2FX/4h?source=csv',
    );
  });
}

extension on ReplaySnapshot {
  /// The same session with its last bar closing at [close] and [free] funds.
  ReplaySnapshot copyWithClose(int close, {int? free}) => ReplaySnapshot(
    instrument: instrument,
    base: base,
    timeframe: timeframe,
    start: start,
    current: current,
    cut: cut,
    from: from,
    bars: [
      ...bars.take(bars.length - 1),
      bar(current, close: close),
    ],
    tradesFrom: tradesFrom,
    trades: trades,
    stats: stats,
    balance: balance,
    feePpm: feePpm,
    free: free ?? this.free,
    position: position,
  );
}
