import 'package:sandchart_mobile/features/chart/domain/entities/candle.dart';
import 'package:sandchart_mobile/features/chart/domain/entities/candle_page.dart';
import 'package:sandchart_mobile/features/chart/domain/entities/instrument.dart';

const btc = InstrumentId.binance('BTCUSDT');
const eth = InstrumentId.binance('ETHUSDT');

const btcInstrument = Instrument(
  id: btc,
  base: 'BTC',
  quote: 'USDT',
  priceScale: 2,
  qtyScale: 5,
);

const int hourMs = 3600000;
const int t0 = 1700000000000 - 1700000000000 % hourMs;

/// A bar at hour [i] after [t0] with close [close] ticks.
Candle bar(int i, {int close = 100}) => Candle(
  openTime: t0 + i * hourMs,
  open: 100,
  high: close + 10,
  low: 90,
  close: close,
  volume: 1,
);

CandlePage pageOf(List<Candle> candles, {bool atStart = false}) => CandlePage(
  instrument: btcInstrument,
  candles: candles,
  atHistoryStart: atStart,
);

extension CandlePageX on CandlePage {
  CandlePage copyWithModuleOff() => CandlePage(
    instrument: instrument,
    candles: candles,
    atHistoryStart: atHistoryStart,
    moduleOff: 'binance',
  );
}
