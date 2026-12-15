import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sandchart_bridge/sandchart_bridge.dart';

import 'package:sandchart_mobile/core/error/failures.dart';
import 'package:sandchart_mobile/features/chart/domain/entities/instrument.dart';
import 'package:sandchart_mobile/features/market/data/datasources/market_engine_data_source.dart';
import 'package:sandchart_mobile/features/market/data/models/market_mappers.dart';
import 'package:sandchart_mobile/features/market/data/repositories/market_repository_impl.dart';

import '../fixtures.dart';

class _MockSource extends Mock implements MarketDataSource;

const _btcDto = InstrumentDto(
  source: 'binance',
  symbol: 'BTCUSDT',
  base: 'BTC',
  quote: 'USDT',
  priceScale: 2,
  qtyScale: 5,
);

void main() {
  late _MockSource source;
  late DateTime now;
  late MarketRepositoryImpl repo;

  setUpAll(() => registerFallbackValue(<InstrumentKeyDto>[]));
  setUp(() {
    source = _MockSource();
    now = DateTime.utc(2026, 12, 15, 12);
    repo = MarketRepositoryImpl.withClock(source, () => now);
  });

  group('mappers', () {
    test('instrument keeps scales and builds the id', () {
      expect(MarketMappers.instrument(_btcDto), btc);
    });

    test('a watchlist row without instrument maps to a null instrument', () {
      const dto = WatchlistItemDto(source: 'binance', symbol: 'SOLUSDT');
      expect(MarketMappers.watchlistItem(dto), solItem);
    });

    test('a quote keeps exact ticks', () {
      const dto = QuoteDto(
        source: 'binance',
        symbol: 'BTCUSDT',
        last: 4250012,
        changeBp: 184,
      );
      expect(MarketMappers.quote(dto), btcQuote);
    });

    test('an id becomes a bridge key', () {
      expect(
        MarketMappers.key(const InstrumentId(source: 'csv', symbol: 'MY')),
        const InstrumentKeyDto(source: 'csv', symbol: 'MY'),
      );
    });
  });

  test('search maps rows to instruments', () async {
    when(() => source.search('btc', 10)).thenAnswer((_) async => [_btcDto]);
    final result = await repo.search('btc', 10);
    expect(result.getRight().toNullable(), [btc]);
  });

  test('watchlist maps rows in order', () async {
    when(source.watchlist).thenAnswer(
      (_) async => const [
        WatchlistItemDto(source: 'binance', symbol: 'SOLUSDT'),
        WatchlistItemDto(
          source: 'binance',
          symbol: 'BTCUSDT',
          instrument: _btcDto,
        ),
      ],
    );
    final result = await repo.watchlist();
    expect(result.getRight().toNullable(), [solItem, btcItem]);
  });

  test('saveWatchlist sends keys in order', () async {
    when(() => source.setWatchlist(any())).thenAnswer((_) async {});
    final result = await repo.saveWatchlist([ethId, btcId]);
    expect(result.isRight(), isTrue);
    verify(
      () => source.setWatchlist(const [
        InstrumentKeyDto(source: 'binance', symbol: 'ETHUSDT'),
        InstrumentKeyDto(source: 'binance', symbol: 'BTCUSDT'),
      ]),
    ).called(1);
  });

  test('bridge errors become Failures, never exceptions', () async {
    when(source.watchlistQuotes).thenThrow(
      const BridgeError(kind: BridgeErrorKind.provider, message: 'HTTP 451'),
    );
    final result = await repo.watchlistQuotes();
    expect(result.getLeft().toNullable(), const ProviderFailure('HTTP 451'));
  });

  group('syncInstruments', () {
    test(
      'downloads once, then answers from memory within the interval',
      () async {
        when(() => source.syncInstruments('binance'))
            .thenAnswer((_) async => 3000);
        expect(
          (await repo.syncInstruments('binance')).getRight().toNullable(),
          3000,
        );
        now = now.add(const Duration(hours: 1));
        expect(
          (await repo.syncInstruments('binance')).getRight().toNullable(),
          3000,
        );
        verify(() => source.syncInstruments('binance')).called(1);
      },
    );

    test('downloads again after the interval', () async {
      when(() => source.syncInstruments('binance'))
          .thenAnswer((_) async => 3000);
      await repo.syncInstruments('binance');
      now = now.add(MarketRepositoryImpl.syncInterval);
      await repo.syncInstruments('binance');
      verify(() => source.syncInstruments('binance')).called(2);
    });

    test('a failed sync is retried on the next call', () async {
      when(() => source.syncInstruments('binance')).thenThrow(
        const BridgeError(kind: BridgeErrorKind.provider, message: 'down'),
      );
      expect((await repo.syncInstruments('binance')).isLeft(), isTrue);
      await repo.syncInstruments('binance');
      verify(() => source.syncInstruments('binance')).called(2);
    });
  });
}
