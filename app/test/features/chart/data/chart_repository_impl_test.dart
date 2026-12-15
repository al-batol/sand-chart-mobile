import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sandchart_bridge/sandchart_bridge.dart';

import 'package:sandchart_mobile/core/error/failures.dart';
import 'package:sandchart_mobile/features/chart/data/datasources/chart_engine_data_source.dart';
import 'package:sandchart_mobile/features/chart/data/models/chart_mappers.dart';
import 'package:sandchart_mobile/features/chart/data/repositories/chart_repository_impl.dart';
import 'package:sandchart_mobile/features/chart/domain/entities/candle.dart';
import 'package:sandchart_mobile/features/chart/domain/entities/instrument.dart';
import 'package:sandchart_mobile/features/chart/domain/entities/last_chart.dart';
import 'package:sandchart_mobile/features/chart/domain/entities/live_update.dart';
import 'package:sandchart_mobile/features/chart/domain/entities/timeframe.dart';

import '../helpers.dart';

class _MockSource extends Mock implements ChartDataSource;

const _dto = CandleDto(
  openTime: 1700000000000,
  open: 4250012,
  high: 9223372036854775807,
  low: 1,
  close: 4250013,
  volume: 987654321,
);

const _candle = Candle(
  openTime: 1700000000000,
  open: 4250012,
  high: 9223372036854775807,
  low: 1,
  close: 4250013,
  volume: 987654321,
);

const _instrumentDto = InstrumentDto(
  source: 'binance',
  symbol: 'BTCUSDT',
  base: 'BTC',
  quote: 'USDT',
  priceScale: 2,
  qtyScale: 5,
);

void main() {
  late _MockSource source;
  late ChartRepositoryImpl repository;

  setUp(() {
    source = _MockSource();
    repository = ChartRepositoryImpl(source);
  });

  group('mappers', () {
    test('candles keep exact 64-bit ticks', () {
      expect(ChartMappers.candle(_dto), _candle);
    });

    test('live events map by kind', () {
      expect(
        ChartMappers.live(
          const LiveEventDto(
            kind: LiveEventKind.candle,
            candles: [_dto],
            closed: false,
            reset: false,
          ),
        ),
        const LiveTick(LiveCandle(candle: _candle, closed: false)),
      );
      expect(
        ChartMappers.live(
          const LiveEventDto(
            kind: LiveEventKind.backfilled,
            candles: [_dto, _dto],
            closed: true,
            reset: true,
          ),
        ),
        const LiveBackfill(candles: [_candle, _candle], reset: true),
      );
      expect(
        ChartMappers.live(
          const LiveEventDto(
            kind: LiveEventKind.disconnected,
            candles: [],
            closed: false,
            reset: false,
          ),
        ),
        const LiveDisconnected(),
      );
    });

    test('last chart: empty pair is none, bad timeframe falls back', () {
      expect(
        ChartMappers.lastChart(
          const LastChartDto(instrument: '', timeframe: '7x', restore: true),
        ),
        const LastChart(id: null, timeframe: Timeframe.h1, restore: true),
      );
      expect(
        ChartMappers.lastChart(
          const LastChartDto(
            instrument: 'binance/ETHUSDT',
            timeframe: '1M',
            restore: false,
          ),
        ),
        const LastChart(id: eth, timeframe: Timeframe.mn1, restore: false),
      );
    });
  });

  test('loadCandles passes codes and maps the page', () async {
    when(
      () => source.loadChart(
        source: 'binance',
        symbol: 'BTCUSDT',
        timeframe: '4h',
        before: 123,
      ),
    ).thenAnswer(
      (_) async => const ChartPageDto(
        instrument: _instrumentDto,
        candles: [_dto],
        atHistoryStart: true,
        warning: 'rate limited',
      ),
    );
    final result = await repository.loadCandles(btc, Timeframe.h4, before: 123);
    final page = result.getRight().toNullable()!;
    expect(page.instrument, btcInstrument);
    expect(page.candles, [_candle]);
    expect(page.atHistoryStart, isTrue);
    expect(page.warning, 'rate limited');
  });

  test('a bridge error becomes a typed Failure', () async {
    when(
      () => source.loadChart(
        source: any(named: 'source'),
        symbol: any(named: 'symbol'),
        timeframe: any(named: 'timeframe'),
        before: any(named: 'before'),
      ),
    ).thenThrow(
      const BridgeError(kind: BridgeErrorKind.provider, message: 'down'),
    );
    final result = await repository.loadCandles(btc, Timeframe.h1);
    expect(result, const Left<Failure, Never>(ProviderFailure('down')));
  });

  test('live stream errors arrive as Left values', () async {
    final controller = StreamController<LiveEventDto>();
    when(
      () => source.watchLive(
        source: 'binance',
        symbol: 'BTCUSDT',
        timeframe: '1m',
      ),
    ).thenAnswer((_) => controller.stream);
    final values = repository.watchLive(btc, Timeframe.m1).toList();
    controller
      ..add(
        const LiveEventDto(
          kind: LiveEventKind.candle,
          candles: [_dto],
          closed: true,
          reset: false,
        ),
      )
      ..addError(
        const BridgeError(kind: BridgeErrorKind.moduleOff, message: 'off'),
      );
    await controller.close();
    final list = await values;
    expect(
      list.first.getRight().toNullable(),
      const LiveTick(LiveCandle(candle: _candle, closed: true)),
    );
    expect(list.last.getLeft().toNullable(), const ModuleOffFailure('off'));
  });

  test('saveLastChart stores source/symbol and the code', () async {
    when(
      () =>
          source.setLastChart(instrument: 'binance/ETHUSDT', timeframe: '15m'),
    ).thenAnswer((_) async {});
    expect(
      await repository.saveLastChart(eth, Timeframe.m15),
      const Right<Failure, Unit>(unit),
    );
  });

  test('lastChart failure is mapped', () async {
    when(source.lastChart).thenThrow(StateError('boom'));
    expect((await repository.lastChart()).isLeft(), isTrue);
  });

  test('InstrumentId default source is binance', () {
    expect(InstrumentId.defaultSource, 'binance');
  });
}
