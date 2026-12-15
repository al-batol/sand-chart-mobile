import 'package:sandchart_mobile/features/chart/domain/entities/instrument.dart';
import 'package:sandchart_mobile/features/market/domain/entities/quote.dart';
import 'package:sandchart_mobile/features/market/domain/entities/watchlist_item.dart';

const btcId = InstrumentId.binance('BTCUSDT');
const ethId = InstrumentId.binance('ETHUSDT');
const solId = InstrumentId.binance('SOLUSDT');

const btc = Instrument(
  id: btcId,
  base: 'BTC',
  quote: 'USDT',
  priceScale: 2,
  qtyScale: 5,
);
const eth = Instrument(
  id: ethId,
  base: 'ETH',
  quote: 'USDT',
  priceScale: 2,
  qtyScale: 4,
);

const btcItem = WatchlistItem(id: btcId, instrument: btc);
const ethItem = WatchlistItem(id: ethId, instrument: eth);
const solItem = WatchlistItem(id: solId); // not synced: no instrument

/// 42 500.12 USDT, +1.84 %.
const btcQuote = Quote(id: btcId, last: 4250012, changeBp: 184);

/// 2 250.00 USDT, -0.05 %.
const ethQuote = Quote(id: ethId, last: 225000, changeBp: -5);
