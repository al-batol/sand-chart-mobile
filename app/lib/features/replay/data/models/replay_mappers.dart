import 'package:sandchart_bridge/sandchart_bridge.dart' as bridge;

import 'package:sandchart_mobile/features/chart/domain/entities/candle.dart';
import 'package:sandchart_mobile/features/chart/domain/entities/candle_page.dart';
import 'package:sandchart_mobile/features/chart/domain/entities/instrument.dart';
import 'package:sandchart_mobile/features/chart/domain/entities/timeframe.dart';
import 'package:sandchart_mobile/features/replay/domain/entities/replay_snapshot.dart';
import 'package:sandchart_mobile/features/replay/domain/entities/replay_trading.dart';

/// Bridge DTOs to replay entities. Ticks and money are copied as they are.
abstract final class ReplayMappers {
  static Candle candle(bridge.CandleDto d) => Candle(
    openTime: d.openTime,
    open: d.open,
    high: d.high,
    low: d.low,
    close: d.close,
    volume: d.volume,
  );

  static Instrument instrument(bridge.InstrumentDto d) => Instrument(
    id: InstrumentId(source: d.source, symbol: d.symbol),
    base: d.base,
    quote: d.quote,
    priceScale: d.priceScale,
    qtyScale: d.qtyScale,
  );

  static CandlePage page(bridge.ChartPageDto d) => CandlePage(
    instrument: instrument(d.instrument),
    candles: d.candles.map(candle).toList(growable: false),
    atHistoryStart: d.atHistoryStart,
    warning: d.warning,
    moduleOff: d.moduleOff,
  );

  static TradeSide side(bridge.TradeSide s) => switch (s) {
    bridge.TradeSide.long => TradeSide.long,
    bridge.TradeSide.short => TradeSide.short,
  };

  static OrderSide orderSide(bridge.ReplayOrderSide s) => switch (s) {
    bridge.ReplayOrderSide.buy => OrderSide.buy,
    bridge.ReplayOrderSide.sell => OrderSide.sell,
  };

  static bridge.ReplayOrderSide toOrderSide(OrderSide s) => switch (s) {
    OrderSide.buy => bridge.ReplayOrderSide.buy,
    OrderSide.sell => bridge.ReplayOrderSide.sell,
  };

  static bridge.ReplayOrderType toOrderType(OrderType t) => switch (t) {
    OrderType.market => bridge.ReplayOrderType.market,
    OrderType.limit => bridge.ReplayOrderType.limit,
  };

  static TradeExit exit(bridge.TradeExit e) => switch (e) {
    bridge.TradeExit.take => TradeExit.take,
    bridge.TradeExit.stop => TradeExit.stop,
    bridge.TradeExit.manual => TradeExit.manual,
    bridge.TradeExit.open => TradeExit.open,
    bridge.TradeExit.unfinished => TradeExit.unfinished,
  };

  static ReplayTrade trade(bridge.TradeDto d) => ReplayTrade(
    side: side(d.side),
    entryTime: d.entryTime,
    entryPrice: d.entryPrice,
    initialStop: d.initialStop,
    stop: d.stop,
    take: d.take,
    exitTime: d.exitTime,
    exitPrice: d.exitPrice,
    exit: exit(d.exit),
    ambiguous: d.ambiguous,
    qty: d.qty,
    risk: d.risk,
    pnl: d.pnl,
    fees: d.fees,
    r: d.r,
  );

  static ReplayStats stats(bridge.ReplayStatsDto d) => ReplayStats(
    count: d.count,
    wins: d.wins,
    losses: d.losses,
    winRate: d.winRate,
    totalR: d.totalR,
    averageR: d.averageR,
    profitFactor: d.profitFactor,
    maxDrawdownR: d.maxDrawdownR,
    longestLosingStreak: d.longestLosingStreak,
    netPnl: d.netPnl,
    fees: d.fees,
    returnPct: d.returnPct,
    balance: d.balance,
    maxDrawdown: d.maxDrawdown,
    maxDrawdownPct: d.maxDrawdownPct,
  );

  static ReplayPosition position(bridge.ReplayPositionDto d) => ReplayPosition(
    side: side(d.side),
    qty: d.qty,
    avgEntry: d.avgEntry,
    stop: d.stop,
    take: d.take,
    risk: d.risk,
    unrealized: d.unrealized,
  );

  static ReplayOrder order(bridge.ReplayOrderDto d) => ReplayOrder(
    id: d.id,
    side: orderSide(d.side),
    qty: d.qty,
    price: d.price,
    stop: d.stop,
    take: d.take,
    placed: d.placed,
  );

  static ReplayCancelled cancelled(bridge.ReplayCancelledDto d) =>
      ReplayCancelled(
        id: d.id,
        time: d.time,
        reason: switch (d.reason) {
          bridge.ReplayCancelReason.positionClosed =>
            CancelReason.positionClosed,
          bridge.ReplayCancelReason.belowStop => CancelReason.belowStop,
        },
      );

  /// Throws [FormatException] for a timeframe code this app does not know.
  static Timeframe timeframe(String code) =>
      Timeframe.tryParse(code) ??
      (throw FormatException('unknown timeframe $code'));

  static ReplaySnapshot snapshot(bridge.ReplayStateDto d) => ReplaySnapshot(
    instrument: instrument(d.instrument),
    base: timeframe(d.base),
    timeframe: timeframe(d.timeframe),
    start: d.start,
    current: d.current,
    cut: d.cut,
    atEnd: d.atEnd,
    caughtUp: d.caughtUp,
    caughtUpAt: d.caughtUpAt,
    partial: d.partial,
    newerError: d.newerError,
    from: d.from,
    bars: d.bars.map(candle).toList(growable: false),
    tradesFrom: d.tradesFrom,
    trades: d.trades.map(trade).toList(growable: false),
    stats: stats(d.stats),
    balance: d.balance,
    feePpm: d.feePpm,
    accountLocked: d.accountLocked,
    position: switch (d.position) {
      final p? => position(p),
      null => null,
    },
    orders: d.orders.map(order).toList(growable: false),
    cancelled: d.cancelled.map(cancelled).toList(growable: false),
    free: d.free,
  );

  static ReplayStepResult step(bridge.ReplayStepDto d) => ReplayStepResult(
    cut: d.cut,
    bars: d.bars,
    stopped: switch (d.stopped) {
      bridge.ReplayStopped.tradeClosed => ReplayStopped.tradeClosed,
      bridge.ReplayStopped.maxBars => ReplayStopped.maxBars,
      bridge.ReplayStopped.caughtUp => ReplayStopped.caughtUp,
      bridge.ReplayStopped.atEnd => ReplayStopped.atEnd,
    },
  );
}
