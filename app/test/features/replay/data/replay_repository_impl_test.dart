import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sandchart_bridge/sandchart_bridge.dart' as bridge;

import 'package:sandchart_mobile/core/error/failures.dart';
import 'package:sandchart_mobile/features/chart/domain/entities/candle.dart';
import 'package:sandchart_mobile/features/chart/domain/entities/timeframe.dart';
import 'package:sandchart_mobile/features/replay/data/datasources/replay_device_files.dart';
import 'package:sandchart_mobile/features/replay/data/datasources/replay_engine_data_source.dart';
import 'package:sandchart_mobile/features/replay/data/models/replay_mappers.dart';
import 'package:sandchart_mobile/features/replay/data/repositories/replay_repository_impl.dart';
import 'package:sandchart_mobile/features/replay/domain/entities/replay_command.dart';
import 'package:sandchart_mobile/features/replay/domain/entities/replay_snapshot.dart';
import 'package:sandchart_mobile/features/replay/domain/entities/replay_trading.dart';

import '../helpers.dart';

class _MockSource extends Mock implements ReplayDataSource;

class _MockFiles extends Mock implements ReplayDeviceFiles;

const _stats = bridge.ReplayStatsDto(
  count: 1,
  wins: 1,
  losses: 0,
  winRate: 1,
  totalR: 2,
  averageR: 2,
  maxDrawdownR: 0,
  longestLosingStreak: 0,
  netPnl: 200,
  fees: 0,
  returnPct: 0.02,
  balance: 1000200,
  maxDrawdown: 0,
  maxDrawdownPct: 0,
);

const _trade = bridge.TradeDto(
  side: bridge.TradeSide.long,
  entryTime: t0 + hourMs,
  entryPrice: 100,
  initialStop: 90,
  stop: 90,
  take: 120,
  exitTime: t0 + 4 * hourMs,
  exitPrice: 120,
  exit: bridge.TradeExit.take,
  ambiguous: false,
  qty: 10,
  risk: 100,
  pnl: 200,
  fees: 0,
  r: 2,
);

bridge.ReplayStateDto _dto({String base = '1h', String tf = '1h'}) =>
    bridge.ReplayStateDto(
      instrument: const bridge.InstrumentDto(
        source: 'binance',
        symbol: 'BTCUSDT',
        base: 'BTC',
        quote: 'USDT',
        priceScale: 2,
        qtyScale: 0,
      ),
      base: base,
      timeframe: tf,
      start: 1,
      current: 1,
      cut: t0 + 2 * hourMs,
      atEnd: false,
      caughtUp: false,
      partial: false,
      from: 1,
      bars: const [
        bridge.CandleDto(
          openTime: t0 + hourMs,
          open: 100,
          high: 9223372036854775807,
          low: 90,
          close: 100,
          volume: 1,
        ),
      ],
      tradesFrom: 0,
      trades: const [_trade],
      stats: _stats,
      balance: 1000000,
      feePpm: 1000,
      accountLocked: true,
      position: const bridge.ReplayPositionDto(
        side: bridge.TradeSide.short,
        qty: 5,
        avgEntry: 110,
        stop: 120,
        risk: 50,
        unrealized: -3,
      ),
      orders: const [
        bridge.ReplayOrderDto(
          id: 2,
          side: bridge.ReplayOrderSide.buy,
          qty: 3,
          price: 95,
          take: 130,
          placed: t0,
        ),
      ],
      cancelled: const [
        bridge.ReplayCancelledDto(
          id: 1,
          time: t0,
          reason: bridge.ReplayCancelReason.belowStop,
        ),
      ],
      free: 999000,
    );

void main() {
  late _MockSource source;
  late _MockFiles files;
  late ReplayRepositoryImpl repo;

  setUpAll(() {
    registerFallbackValue(bridge.ReplayOrderSide.buy);
    registerFallbackValue(bridge.ReplayOrderType.market);
  });

  setUp(() {
    source = _MockSource();
    files = _MockFiles();
    repo = ReplayRepositoryImpl(source, files);
  });

  group('mappers', () {
    test('a state keeps exact ticks and every part', () {
      final s = ReplayMappers.snapshot(_dto());
      expect(s.instrument.id, btc);
      expect((s.base, s.timeframe), (Timeframe.h1, Timeframe.h1));
      expect(
        s.bars.single,
        const Candle(
          openTime: t0 + hourMs,
          open: 100,
          high: 9223372036854775807,
          low: 90,
          close: 100,
          volume: 1,
        ),
      );
      expect(s.trades.single, closedTrade);
      expect(s.stats.netPnl, 200);
      expect(s.stats.profitFactor, isNull);
      expect(
        s.position,
        const ReplayPosition(
          side: TradeSide.short,
          qty: 5,
          avgEntry: 110,
          stop: 120,
          risk: 50,
          unrealized: -3,
        ),
      );
      expect(s.position!.closingSide, OrderSide.buy);
      expect(s.orders.single.take, 130);
      expect(s.orders.single.side, OrderSide.buy);
      expect(s.cancelled.single.reason, CancelReason.belowStop);
      expect(
        (s.balance, s.feePpm, s.free, s.accountLocked),
        (1000000, 1000, 999000, true),
      );
      expect(s.finished, isFalse);
    });

    test('step results map every reason', () {
      for (final (d, want) in [
        (bridge.ReplayStopped.tradeClosed, ReplayStopped.tradeClosed),
        (bridge.ReplayStopped.maxBars, ReplayStopped.maxBars),
        (bridge.ReplayStopped.caughtUp, ReplayStopped.caughtUp),
        (bridge.ReplayStopped.atEnd, ReplayStopped.atEnd),
      ]) {
        expect(
          ReplayMappers.step(bridge.ReplayStepDto(cut: 1, bars: 2, stopped: d)),
          ReplayStepResult(cut: 1, bars: 2, stopped: want),
        );
      }
    });
  });

  group('repository', () {
    test('start candles are a chart page', () async {
      when(
        () => source.loadChart(
          source: 'binance',
          symbol: 'BTCUSDT',
          timeframe: '1h',
          before: 5,
        ),
      ).thenAnswer(
        (_) async => bridge.ChartPageDto(
          instrument: _dto().instrument,
          candles: _dto().bars,
          atHistoryStart: true,
        ),
      );
      final page = (await repo.loadStartCandles(
        btc,
        Timeframe.h1,
        before: 5,
      )).getRight().toNullable()!;
      expect(page.instrument, btcInstrument);
      expect(page.candles.single.high, 9223372036854775807);
      expect(page.atHistoryStart, isTrue);
    });

    test('start sends the pair and base code', () async {
      when(
        () => source.start(
          source: 'binance',
          symbol: 'BTCUSDT',
          base: '4h',
          startTime: t0,
        ),
      ).thenAnswer((_) async => _dto(base: '4h', tf: '4h'));
      final r = await repo.start(btc, Timeframe.h4, t0);
      expect(r.getRight().toNullable()!.base, Timeframe.h4);
    });

    test('startNear sends the time', () async {
      when(
        () => source.startNear(
          source: 'binance',
          symbol: 'BTCUSDT',
          base: '1h',
          time: 5,
        ),
      ).thenAnswer((_) async => _dto());
      expect((await repo.startNear(btc, Timeframe.h1, 5)).isRight(), isTrue);
    });

    test('a bridge refusal becomes a failure with its message', () async {
      when(() => source.step(1)).thenThrow(
        const bridge.BridgeError(
          kind: bridge.BridgeErrorKind.invalidInput,
          message: 'caught up',
        ),
      );
      expect(
        await repo.step(1),
        const Left<Failure, int>(InvalidInputFailure('caught up')),
      );
    });

    test('an unknown timeframe code is an unexpected failure', () async {
      when(() => source.state(timeframe: '1h', cursor: 0, tradesFrom: 0))
          .thenAnswer((_) async => _dto(tf: '7x'));
      final r = await repo.state(Timeframe.h1);
      expect(r.getLeft().toNullable(), isA<UnexpectedFailure>());
    });

    test('state passes the cursors', () async {
      when(() => source.state(timeframe: '4h', cursor: 3, tradesFrom: 1))
          .thenAnswer((_) async => _dto(tf: '4h'));
      await repo.state(Timeframe.h4, cursor: 3, tradesFrom: 1);
      verify(() => source.state(timeframe: '4h', cursor: 3, tradesFrom: 1))
          .called(1);
    });

    test('stepUntilExit maps the outcome', () async {
      when(() => source.stepUntilExit(50)).thenAnswer(
        (_) async => const bridge.ReplayStepDto(
          cut: 9,
          bars: 3,
          stopped: bridge.ReplayStopped.tradeClosed,
        ),
      );
      expect(
        await repo.stepUntilExit(50),
        const Right<Failure, ReplayStepResult>(
          ReplayStepResult(cut: 9, bars: 3, stopped: ReplayStopped.tradeClosed),
        ),
      );
    });

    group('commands go to their bridge call at the cut', () {
      setUp(() {
        when(
          () => source.order(
            cut: any(named: 'cut'),
            side: any(named: 'side'),
            type: any(named: 'type'),
            qty: any(named: 'qty'),
            price: any(named: 'price'),
            stop: any(named: 'stop'),
            take: any(named: 'take'),
          ),
        ).thenAnswer((_) async {});
        when(
          () => source.cancel(
            cut: any(named: 'cut'),
            id: any(named: 'id'),
          ),
        ).thenAnswer((_) async {});
        when(
          () => source.modify(
            cut: any(named: 'cut'),
            id: any(named: 'id'),
            price: any(named: 'price'),
            qty: any(named: 'qty'),
          ),
        ).thenAnswer((_) async {});
        when(
          () => source.protect(
            cut: any(named: 'cut'),
            noTake: any(named: 'noTake'),
            stop: any(named: 'stop'),
            take: any(named: 'take'),
          ),
        ).thenAnswer((_) async {});
        when(() => source.close(cut: any(named: 'cut')))
            .thenAnswer((_) async {});
      });

      test('order', () async {
        await repo.command(
          7,
          const PlaceOrder(
            side: OrderSide.sell,
            type: OrderType.limit,
            qty: 2,
            price: 3,
            stop: 4,
            take: 1,
          ),
        );
        verify(
          () => source.order(
            cut: 7,
            side: bridge.ReplayOrderSide.sell,
            type: bridge.ReplayOrderType.limit,
            qty: 2,
            price: 3,
            stop: 4,
            take: 1,
          ),
        ).called(1);
      });

      test('cancel, modify, protect and close', () async {
        await repo.command(7, const CancelOrder(2));
        await repo.command(7, const ModifyOrder(2, price: 5));
        await repo.command(7, const ProtectPosition(stop: 8, removeTake: true));
        await repo.command(7, const ClosePosition());
        verify(() => source.cancel(cut: 7, id: 2)).called(1);
        verify(() => source.modify(cut: 7, id: 2, price: 5)).called(1);
        verify(() => source.protect(cut: 7, stop: 8, noTake: true)).called(1);
        verify(() => source.close(cut: 7)).called(1);
      });
    });

    test('export reads the name and the bytes', () async {
      when(() => source.fileName())
          .thenAnswer((_) async => 'BTCUSDT-1h.replay');
      when(() => source.export()).thenAnswer((_) async => [1, 2, 3]);
      expect(
        await repo.export(),
        const Right<Failure, ReplayFileData>(
          ReplayFileData(name: 'BTCUSDT-1h.replay', bytes: [1, 2, 3]),
        ),
      );
    });

    test('open, account and exit call through', () async {
      when(() => source.open([9])).thenAnswer((_) async => _dto());
      when(() => source.setAccount(balance: 1, feePpm: 2))
          .thenAnswer((_) async {});
      when(() => source.exit()).thenAnswer((_) async {});
      expect((await repo.open([9])).isRight(), isTrue);
      expect(
        await repo.setAccount(balance: 1, feePpm: 2),
        const Right<Failure, Unit>(unit),
      );
      expect(await repo.exit(), const Right<Failure, Unit>(unit));
    });

    test('pick passes the size cap and a cancel through', () async {
      when(() => files.pick(maxBytes: any(named: 'maxBytes')))
          .thenAnswer((_) async => null);
      expect(await repo.pickFile(), const Right<Failure, List<int>?>(null));
      verify(() => files.pick(maxBytes: 32 * 1024 * 1024)).called(1);
    });

    test('a file over the cap is invalid input', () async {
      when(() => files.pick(maxBytes: any(named: 'maxBytes')))
          .thenThrow(const FileSystemException('too big', 'a.replay'));
      final r = await repo.pickFile();
      expect(r.getLeft().toNullable(), isA<InvalidInputFailure>());
    });

    test('share hands the name, bytes and origin over', () async {
      when(() => files.share(any(), any(), origin: any(named: 'origin')))
          .thenAnswer((_) async => true);
      expect(
        await repo.shareFile(
          const ReplayFileData(name: 'a.replay', bytes: [1]),
          origin: (1, 2, 3, 4),
        ),
        const Right<Failure, bool>(true),
      );
      verify(() => files.share('a.replay', [1], origin: (1.0, 2.0, 3.0, 4.0)))
          .called(1);
    });
  });
}
