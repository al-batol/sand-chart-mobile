import 'package:flutter_test/flutter_test.dart';

import 'package:sandchart_mobile/features/chart/domain/entities/candle.dart';
import 'package:sandchart_mobile/features/chart/domain/entities/instrument.dart';
import 'package:sandchart_mobile/features/chart/domain/entities/timeframe.dart';

void main() {
  group('InstrumentId', () {
    test('key is source/symbol like desktop stores it', () {
      expect(const InstrumentId.binance('BTCUSDT').key, 'binance/BTCUSDT');
    });

    test('parses source/symbol and a bare symbol', () {
      expect(
        InstrumentId.tryParse('csv/MYDATA'),
        const InstrumentId(source: 'csv', symbol: 'MYDATA'),
      );
      expect(
        InstrumentId.tryParse('ETHUSDT'),
        const InstrumentId.binance('ETHUSDT'),
      );
    });

    test('refuses empty and malformed text', () {
      for (final text in ['', '  ', '/BTC', 'binance/', 'a/b/c']) {
        expect(InstrumentId.tryParse(text), isNull, reason: text);
      }
    });
  });

  test('Instrument shows base/quote', () {
    const i = Instrument(
      id: InstrumentId.binance('BTCUSDT'),
      base: 'BTC',
      quote: 'USDT',
      priceScale: 2,
      qtyScale: 5,
    );
    expect(i.displayName, 'BTC/USDT');
    expect(i.symbol, 'BTCUSDT');
  });

  test('Candle keeps 64-bit ticks and compares by value', () {
    const a = Candle(
      openTime: 1700000000000,
      open: 1,
      high: 9223372036854775807,
      low: 1,
      close: 2,
      volume: 3,
    );
    const b = Candle(
      openTime: 1700000000000,
      open: 1,
      high: 9223372036854775807,
      low: 1,
      close: 2,
      volume: 3,
    );
    expect(a, b);
    expect(a.isBullish, isTrue);
  });

  group('Timeframe', () {
    test('codes match the engine, case-sensitive', () {
      expect(Timeframe.values.map((t) => t.code), [
        '1m', '3m', '5m', '15m', '30m', '1h', '2h', '4h', //
        '6h', '8h', '12h', '1d', '3d', '1w', '1M',
      ]);
      expect(Timeframe.tryParse('1M'), Timeframe.mn1);
      expect(Timeframe.tryParse('1m'), Timeframe.m1);
      expect(Timeframe.tryParse('7x'), isNull);
    });

    test('a month has no fixed length', () {
      expect(Timeframe.mn1.fixedDuration, isNull);
      expect(Timeframe.h4.approxMs, 4 * 3600 * 1000);
    });
  });
}
