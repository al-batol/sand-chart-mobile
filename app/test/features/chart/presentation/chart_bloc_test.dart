import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import 'package:sandchart_mobile/core/error/failures.dart';
import 'package:sandchart_mobile/features/chart/domain/entities/candle.dart';
import 'package:sandchart_mobile/features/chart/domain/entities/live_update.dart';
import 'package:sandchart_mobile/features/chart/domain/entities/timeframe.dart';
import 'package:sandchart_mobile/features/chart/domain/repositories/chart_repository.dart';
import 'package:sandchart_mobile/features/chart/domain/usecases/last_chart_usecases.dart';
import 'package:sandchart_mobile/features/chart/domain/usecases/load_candles.dart';
import 'package:sandchart_mobile/features/chart/domain/usecases/load_older_candles.dart';
import 'package:sandchart_mobile/features/chart/domain/usecases/watch_live_candles.dart';
import 'package:sandchart_mobile/features/chart/presentation/bloc/chart_bloc.dart';

import '../helpers.dart';

class _MockRepository extends Mock implements ChartRepository;

void main() {
  late _MockRepository repo;
  late StreamController<Either<Failure, LiveUpdate>> live;

  ChartBloc build() => ChartBloc(
    LoadCandles(repo),
    LoadOlderCandles(repo),
    WatchLiveCandles(repo),
    SaveLastChart(repo),
  );

  setUpAll(() {
    registerFallbackValue(btc);
    registerFallbackValue(Timeframe.h1);
  });

  setUp(() {
    repo = _MockRepository();
    live = StreamController.broadcast();
    when(() => repo.watchLive(any(), any())).thenAnswer((_) => live.stream);
    when(() => repo.saveLastChart(any(), any()))
        .thenAnswer((_) async => const Right(unit));
    when(() => repo.loadCandles(btc, Timeframe.h1))
        .thenAnswer((_) async => Right(pageOf([bar(0), bar(1)])));
  });

  tearDown(() => live.close());

  group('merge helpers', () {
    test('upsert replaces the same bar and appends a newer one', () {
      final base = [bar(0), bar(1)];
      expect(upsertCandle(base, bar(1, close: 200)), [
        bar(0),
        bar(1, close: 200),
      ]);
      expect(upsertCandle(base, bar(2)), [bar(0), bar(1), bar(2)]);
      expect(upsertCandle(const [], bar(5)), [bar(5)]);
    });

    test('merge sorts by time and the newer series wins', () {
      expect(
        mergeCandles([bar(0), bar(1), bar(2)], [bar(2, close: 7), bar(3)]),
        [bar(0), bar(1), bar(2, close: 7), bar(3)],
      );
      expect(mergeCandles([bar(0)], [bar(1)]), [bar(0), bar(1)]);
    });
  });

  blocTest<ChartBloc, ChartState>(
    'opens: loading, ready with candles, then follows live',
    build: build,
    act: (b) async {
      b.add(const ChartOpened(btc, Timeframe.h1));
      await Future<void>.delayed(Duration.zero);
      live
        ..add(
          const Right(
            LiveTick(
              LiveCandle(
                candle: Candle(
                  openTime: t0 + hourMs,
                  open: 100,
                  high: 120,
                  low: 90,
                  close: 115,
                  volume: 2,
                ),
                closed: false,
              ),
            ),
          ),
        )
        ..add(Right(LiveTick(LiveCandle(candle: bar(2), closed: false))));
    },
    wait: const Duration(milliseconds: 10),
    expect: () => [
      isA<ChartState>()
          .having((s) => s.status, 'status', ChartStatus.loading)
          .having((s) => s.id, 'id', btc),
      isA<ChartState>()
          .having((s) => s.status, 'status', ChartStatus.ready)
          .having((s) => s.instrument, 'instrument', btcInstrument)
          .having((s) => s.candles.length, 'candles', 2),
      isA<ChartState>().having((s) => s.live, 'live', LiveStatus.connecting),
      isA<ChartState>()
          .having((s) => s.live, 'live', LiveStatus.live)
          .having((s) => s.candles.last.close, 'replaced close', 115),
      isA<ChartState>().having((s) => s.candles.length, 'appended', 3),
    ],
    verify: (_) =>
        verify(() => repo.saveLastChart(btc, Timeframe.h1)).called(1),
  );

  blocTest<ChartBloc, ChartState>(
    'a failed load shows failure and does not stream',
    build: () {
      when(() => repo.loadCandles(btc, Timeframe.h1))
          .thenAnswer((_) async => const Left(ProviderFailure('down')));
      return build();
    },
    act: (b) => b.add(const ChartOpened(btc, Timeframe.h1)),
    expect: () => [
      isA<ChartState>().having((s) => s.status, 's', ChartStatus.loading),
      isA<ChartState>()
          .having((s) => s.status, 's', ChartStatus.failure)
          .having((s) => s.failure, 'f', const ProviderFailure('down')),
    ],
    verify: (_) => verifyNever(() => repo.watchLive(any(), any())),
  );

  blocTest<ChartBloc, ChartState>(
    'a module that is off shows the cache without live',
    build: () {
      when(() => repo.loadCandles(btc, Timeframe.h1))
          .thenAnswer((_) async => Right(pageOf([bar(0)]).copyWithModuleOff()));
      return build();
    },
    act: (b) => b.add(const ChartOpened(btc, Timeframe.h1)),
    skip: 1,
    expect: () => [
      isA<ChartState>()
          .having((s) => s.moduleOff, 'module', 'binance')
          .having((s) => s.live, 'live', LiveStatus.off),
    ],
    verify: (_) => verifyNever(() => repo.watchLive(any(), any())),
  );

  blocTest<ChartBloc, ChartState>(
    'backfill: reset replaces the series, otherwise merges',
    build: build,
    act: (b) async {
      b.add(const ChartOpened(btc, Timeframe.h1));
      await Future<void>.delayed(Duration.zero);
      live.add(
        Right(LiveBackfill(candles: [bar(1, close: 9), bar(2)], reset: false)),
      );
      await Future<void>.delayed(Duration.zero);
      live.add(Right(LiveBackfill(candles: [bar(10)], reset: true)));
      await Future<void>.delayed(Duration.zero);
      live.add(const Right(LiveDisconnected()));
    },
    wait: const Duration(milliseconds: 10),
    skip: 3,
    expect: () => [
      isA<ChartState>().having((s) => s.candles, 'merged', [
        bar(0),
        bar(1, close: 9),
        bar(2),
      ]),
      isA<ChartState>()
          .having((s) => s.candles, 'reset', [bar(10)])
          .having((s) => s.seriesId, 'new series', 3),
      isA<ChartState>().having((s) => s.live, 'live', LiveStatus.disconnected),
    ],
  );

  blocTest<ChartBloc, ChartState>(
    'older page is prepended; an empty page marks the history start',
    build: () {
      when(() => repo.loadCandles(btc, Timeframe.h1, before: t0))
          .thenAnswer((_) async => Right(pageOf([bar(-2), bar(-1)])));
      when(() => repo.loadCandles(btc, Timeframe.h1, before: t0 - 2 * hourMs))
          .thenAnswer((_) async => Right(pageOf(const [])));
      return build();
    },
    act: (b) async {
      b.add(const ChartOpened(btc, Timeframe.h1));
      await Future<void>.delayed(Duration.zero);
      b.add(const ChartOlderRequested());
      await Future<void>.delayed(Duration.zero);
      b.add(const ChartOlderRequested());
    },
    wait: const Duration(milliseconds: 10),
    skip: 3,
    expect: () => [
      isA<ChartState>().having((s) => s.loadingOlder, 'loading', true),
      isA<ChartState>()
          .having((s) => s.candles.first, 'first', bar(-2))
          .having((s) => s.candles.length, 'n', 4)
          .having((s) => s.atHistoryStart, 'start', false),
      isA<ChartState>().having((s) => s.loadingOlder, 'loading', true),
      isA<ChartState>()
          .having((s) => s.atHistoryStart, 'start', true)
          .having((s) => s.candles.length, 'n', 4),
    ],
  );

  blocTest<ChartBloc, ChartState>(
    'a failed older page counts a failure so the chart can ask again',
    build: () {
      when(() => repo.loadCandles(btc, Timeframe.h1, before: t0))
          .thenAnswer((_) async => const Left(ProviderFailure('x')));
      return build();
    },
    act: (b) async {
      b.add(const ChartOpened(btc, Timeframe.h1));
      await Future<void>.delayed(Duration.zero);
      b.add(const ChartOlderRequested());
    },
    wait: const Duration(milliseconds: 10),
    skip: 4,
    expect: () => [
      isA<ChartState>()
          .having((s) => s.olderFailures, 'failures', 1)
          .having((s) => s.loadingOlder, 'loading', false),
    ],
  );

  blocTest<ChartBloc, ChartState>(
    'pause stops live; resume backfills and follows again',
    build: () {
      var calls = 0;
      when(() => repo.loadCandles(btc, Timeframe.h1)).thenAnswer(
        (_) async => Right(
          pageOf(calls++ == 0 ? [bar(0), bar(1)] : [bar(1, close: 5), bar(2)]),
        ),
      );
      return build();
    },
    act: (b) async {
      b.add(const ChartOpened(btc, Timeframe.h1));
      await Future<void>.delayed(Duration.zero);
      b.add(const ChartPaused());
      await Future<void>.delayed(Duration.zero);
      b.add(const ChartResumed());
    },
    wait: const Duration(milliseconds: 10),
    skip: 3,
    expect: () => [
      isA<ChartState>().having((s) => s.live, 'live', LiveStatus.paused),
      isA<ChartState>().having((s) => s.candles, 'backfilled', [
        bar(0),
        bar(1, close: 5),
        bar(2),
      ]),
      isA<ChartState>().having((s) => s.live, 'live', LiveStatus.connecting),
    ],
    verify: (_) => verify(() => repo.watchLive(btc, Timeframe.h1)).called(2),
  );

  blocTest<ChartBloc, ChartState>(
    'opening another timeframe restarts the session',
    build: () {
      when(() => repo.loadCandles(btc, Timeframe.m5))
          .thenAnswer((_) async => Right(pageOf([bar(7)])));
      return build();
    },
    act: (b) async {
      b.add(const ChartOpened(btc, Timeframe.h1));
      await Future<void>.delayed(Duration.zero);
      b.add(const ChartOpened(btc, Timeframe.m5));
    },
    wait: const Duration(milliseconds: 10),
    verify: (b) {
      expect(b.state.timeframe, Timeframe.m5);
      expect(b.state.candles, [bar(7)]);
      verify(() => repo.saveLastChart(btc, Timeframe.m5)).called(1);
    },
  );
}
