import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import 'package:sandchart_mobile/core/error/failures.dart';
import 'package:sandchart_mobile/core/usecase/usecase.dart';
import 'package:sandchart_mobile/features/chart/domain/entities/instrument.dart';
import 'package:sandchart_mobile/features/chart/domain/entities/last_chart.dart';
import 'package:sandchart_mobile/features/chart/domain/entities/timeframe.dart';
import 'package:sandchart_mobile/features/chart/domain/usecases/last_chart_usecases.dart';
import 'package:sandchart_mobile/features/market/domain/usecases/edit_watchlist.dart';
import 'package:sandchart_mobile/features/market/domain/usecases/get_watchlist.dart';
import 'package:sandchart_mobile/features/market/domain/usecases/get_watchlist_quotes.dart';
import 'package:sandchart_mobile/features/market/presentation/cubit/watchlist_cubit.dart';

import '../fixtures.dart';

class _MockGet extends Mock implements GetWatchlist;

class _MockQuotes extends Mock implements GetWatchlistQuotes;

class _MockAdd extends Mock implements AddToWatchlist;

class _MockRemove extends Mock implements RemoveFromWatchlist;

class _MockMove extends Mock implements MoveInWatchlist;

class _MockLastChart extends Mock implements GetLastChart;

void main() {
  late _MockGet get;
  late _MockQuotes quotes;
  late _MockAdd add;
  late _MockRemove remove;
  late _MockMove move;
  late _MockLastChart lastChart;

  setUpAll(() {
    registerFallbackValue(const NoParams());
    registerFallbackValue(btcId);
    registerFallbackValue(const MoveParams(from: 0, to: 0));
  });

  setUp(() {
    get = _MockGet();
    quotes = _MockQuotes();
    add = _MockAdd();
    remove = _MockRemove();
    move = _MockMove();
    lastChart = _MockLastChart();
    when(() => quotes(any()))
        .thenAnswer((_) async => const Right([btcQuote, ethQuote]));
  });

  WatchlistCubit build() =>
      WatchlistCubit(get, quotes, add, remove, move, lastChart);

  final quoteMap = {btcId: btcQuote, ethId: ethQuote};
  const ready = WatchlistState(
    status: WatchlistStatus.ready,
    items: [btcItem, ethItem],
  );

  blocTest<WatchlistCubit, WatchlistState>(
    'load shows the list, then its quotes',
    setUp: () =>
        when(() => get(any()))
            .thenAnswer((_) async => const Right([btcItem, ethItem])),
    build: build,
    act: (c) => c.load(),
    expect: () => [
      const WatchlistState(status: WatchlistStatus.loading),
      ready,
      ready.copyWith(quotes: quoteMap),
    ],
  );

  blocTest<WatchlistCubit, WatchlistState>(
    'an empty list asks for no quotes',
    setUp: () =>
        when(() => get(any())).thenAnswer((_) async => const Right([])),
    build: build,
    act: (c) => c.load(),
    expect: () => const [
      WatchlistState(status: WatchlistStatus.loading),
      WatchlistState(status: WatchlistStatus.ready),
    ],
    verify: (_) => verifyNever(() => quotes(any())),
  );

  blocTest<WatchlistCubit, WatchlistState>(
    'a failed load shows the failure',
    setUp: () =>
        when(() => get(any()))
            .thenAnswer((_) async => const Left(StorageFailure('db'))),
    build: build,
    act: (c) => c.load(),
    expect: () => const [
      WatchlistState(status: WatchlistStatus.loading),
      WatchlistState(
        status: WatchlistStatus.failure,
        failure: StorageFailure('db'),
      ),
    ],
  );

  blocTest<WatchlistCubit, WatchlistState>(
    'failed quotes keep the older ones',
    setUp: () =>
        when(() => quotes(any()))
            .thenAnswer((_) async => const Left(ProviderFailure('451'))),
    build: build,
    seed: () => ready.copyWith(quotes: quoteMap),
    act: (c) => c.refreshQuotes(),
    expect: () => [
      ready.copyWith(
        quotes: quoteMap,
        quotesFailure: const ProviderFailure('451'),
      ),
    ],
  );

  blocTest<WatchlistCubit, WatchlistState>(
    'add shows the saved list and refreshes quotes',
    setUp: () =>
        when(() => add(ethId))
            .thenAnswer((_) async => const Right([btcItem, ethItem])),
    build: build,
    seed: () =>
        const WatchlistState(status: WatchlistStatus.ready, items: [btcItem]),
    act: (c) => c.add(ethId),
    expect: () => [ready, ready.copyWith(quotes: quoteMap)],
  );

  blocTest<WatchlistCubit, WatchlistState>(
    'toggle removes a listed pair',
    setUp: () =>
        when(() => remove(ethId))
            .thenAnswer((_) async => const Right([btcItem])),
    build: build,
    seed: () => ready,
    act: (c) => c.toggle(ethId),
    expect: () => const [
      WatchlistState(status: WatchlistStatus.ready, items: [btcItem]),
    ],
  );

  blocTest<WatchlistCubit, WatchlistState>(
    'move shows the new order at once and reverts it when saving fails',
    setUp: () =>
        when(() => move(any()))
            .thenAnswer((_) async => const Left(StorageFailure('db'))),
    build: build,
    seed: () => ready,
    act: (c) => c.move(0, 1),
    expect: () => [
      ready.copyWith(items: const [ethItem, btcItem]),
      ready.copyWith(editFailure: const StorageFailure('db')),
    ],
    verify: (_) =>
        verify(() => move(const MoveParams(from: 0, to: 1))).called(1),
  );

  test('contains looks up by id', () {
    expect(ready.contains(btcId), isTrue);
    expect(ready.contains(const InstrumentId.binance('XRPUSDT')), isFalse);
  });

  testWidgets('quotes poll while a screen shows them and stop after', (
    tester,
  ) async {
    final cubit = build()
      ..emit(ready)
      ..startQuotePolling()
      ..startQuotePolling(); // two screens
    await tester.pump(WatchlistCubit.quoteInterval);
    verify(() => quotes(any())).called(1);
    cubit.stopQuotePolling();
    await tester.pump(WatchlistCubit.quoteInterval);
    verify(() => quotes(any())).called(1); // one screen still visible
    cubit.stopQuotePolling();
    await tester.pump(WatchlistCubit.quoteInterval * 3);
    verifyNever(() => quotes(any()));
    await cubit.close();
  });

  group('chartTimeframe', () {
    test('uses the timeframe of the last opened chart', () async {
      final tf = Timeframe.tryParse('4h')!;
      when(() => lastChart(any())).thenAnswer(
        (_) async => Right(LastChart(id: btcId, timeframe: tf, restore: true)),
      );
      expect(await build().chartTimeframe(fallback: '1h'), '4h');
    });

    test('falls back when it cannot be read', () async {
      when(() => lastChart(any()))
          .thenAnswer((_) async => const Left(StorageFailure('db')));
      expect(await build().chartTimeframe(fallback: '1h'), '1h');
    });
  });
}
