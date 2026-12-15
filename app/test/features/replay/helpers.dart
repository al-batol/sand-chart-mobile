import 'package:sandchart_mobile/features/chart/domain/entities/candle.dart';
import 'package:sandchart_mobile/features/chart/domain/entities/instrument.dart';
import 'package:sandchart_mobile/features/chart/domain/entities/timeframe.dart';
import 'package:sandchart_mobile/features/replay/domain/entities/replay_snapshot.dart';
import 'package:sandchart_mobile/features/replay/domain/entities/replay_trading.dart';

const btc = InstrumentId.binance('BTCUSDT');

const btcInstrument = Instrument(
  id: btc,
  base: 'BTC',
  quote: 'USDT',
  priceScale: 2,
  qtyScale: 0,
);

const int hourMs = 3600000;
const int t0 = 1700000000000 - 1700000000000 % hourMs;

/// The 1h bar at hour [i] after [t0].
Candle bar(int i, {int close = 100}) => Candle(
  openTime: t0 + i * hourMs,
  open: 100,
  high: close + 10,
  low: 90,
  close: close,
  volume: 1,
);

const openTrade = ReplayTrade(
  side: TradeSide.long,
  entryTime: t0 + hourMs,
  entryPrice: 100,
  initialStop: 90,
  stop: 90,
  take: 120,
  exit: TradeExit.open,
  qty: 10,
  risk: 100,
  pnl: 20,
  fees: 0,
  r: 0.2,
);

const closedTrade = ReplayTrade(
  side: TradeSide.long,
  entryTime: t0 + hourMs,
  entryPrice: 100,
  initialStop: 90,
  stop: 90,
  take: 120,
  exitTime: t0 + 4 * hourMs,
  exitPrice: 120,
  exit: TradeExit.take,
  qty: 10,
  risk: 100,
  pnl: 200,
  fees: 0,
  r: 2,
);

/// A 1h session revealed through bar [current], bars from [from] on.
ReplaySnapshot snapshot({
  int current = 1,
  int from = 0,
  Timeframe timeframe = Timeframe.h1,
  List<ReplayTrade> trades = const [],
  int tradesFrom = 0,
  ReplayPosition? position,
  List<ReplayOrder> orders = const [],
  List<ReplayCancelled> cancelled = const [],
  bool atEnd = false,
  int? caughtUpAt,
  ReplayStats stats = const ReplayStats(balance: 1000000),
  bool accountLocked = false,
}) => ReplaySnapshot(
  instrument: btcInstrument,
  base: Timeframe.h1,
  timeframe: timeframe,
  start: 1,
  current: current,
  cut: t0 + (current + 1) * hourMs,
  from: from,
  bars: [for (var i = from; i <= current; i++) bar(i)],
  tradesFrom: tradesFrom,
  trades: trades,
  stats: stats,
  balance: 1000000,
  feePpm: 0,
  free: 1000000,
  position: position,
  orders: orders,
  cancelled: cancelled,
  atEnd: atEnd,
  caughtUp: caughtUpAt != null,
  caughtUpAt: caughtUpAt,
  accountLocked: accountLocked,
);
