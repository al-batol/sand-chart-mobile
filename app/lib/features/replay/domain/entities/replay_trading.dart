import 'package:equatable/equatable.dart';

/// The direction of a position or a trade.
enum TradeSide { long, short }

/// The side of an order: a buy opens or adds to a long, or reduces a short.
enum OrderSide {
  buy,
  sell;

  /// The position an order of this side opens.
  TradeSide get opens => this == buy ? TradeSide.long : TradeSide.short;
}

/// A market order fills at the close of the bar on screen; a limit waits.
enum OrderType { market, limit }

/// Why a trade ended, or that it has not.
enum TradeExit {
  take,
  stop,
  manual,

  /// Still open at the cut.
  open,

  /// Still open when the replay caught up with real time; does not count.
  unfinished;

  /// The trade has an exit and counts in the statistics.
  bool get isClosed => this == take || this == stop || this == manual;
}

/// Why the session cancelled an order by itself.
enum CancelReason {
  /// The position went flat.
  positionClosed,

  /// The stop reached the price of a limit that adds to the position.
  belowStop,
}

/// One trade, flat to flat, as the engine simulated it. Prices are price
/// ticks; money ([risk], [pnl], [fees]) is quote price ticks.
final class ReplayTrade extends Equatable {
  const ReplayTrade({
    required this.side,
    required this.entryTime,
    required this.entryPrice,
    required this.initialStop,
    required this.stop,
    required this.exit,
    required this.qty,
    required this.risk,
    required this.pnl,
    required this.fees,
    required this.r,
    this.take,
    this.exitTime,
    this.exitPrice,
    this.ambiguous = false,
  });

  final TradeSide side;

  /// Open time of the bar of the first fill.
  final int entryTime;
  final int entryPrice;
  final int initialStop;
  final int stop;
  final int? take;

  /// Open time of the bar of the last reducing fill; `null` while open.
  final int? exitTime;
  final int? exitPrice;
  final TradeExit exit;

  /// The stop bar also touched the take: the engine assumed the stop.
  final bool ambiguous;

  /// Largest quantity held, in quantity ticks.
  final int qty;
  final int risk;

  /// Net of fees; while open, marked to the close at the cut.
  final int pnl;
  final int fees;

  /// [pnl] in multiples of [risk].
  final double r;

  @override
  List<Object?> get props => [
    side,
    entryTime,
    entryPrice,
    initialStop,
    stop,
    take,
    exitTime,
    exitPrice,
    exit,
    ambiguous,
    qty,
    risk,
    pnl,
    fees,
    r,
  ];
}

/// Statistics over the closed trades, computed by the engine.
final class ReplayStats extends Equatable {
  const ReplayStats({
    this.count = 0,
    this.wins = 0,
    this.losses = 0,
    this.winRate = 0,
    this.totalR = 0,
    this.averageR = 0,
    this.profitFactor,
    this.maxDrawdownR = 0,
    this.longestLosingStreak = 0,
    this.netPnl = 0,
    this.fees = 0,
    this.returnPct = 0,
    this.balance = 0,
    this.maxDrawdown = 0,
    this.maxDrawdownPct = 0,
  });

  final int count;
  final int wins;
  final int losses;

  /// 0 to 1.
  final double winRate;
  final double totalR;
  final double averageR;

  /// `null` without losses.
  final double? profitFactor;
  final double maxDrawdownR;
  final int longestLosingStreak;

  /// Quote price ticks.
  final int netPnl;
  final int fees;

  /// [netPnl] in percent of the starting balance.
  final double returnPct;

  /// Starting balance plus [netPnl].
  final int balance;
  final int maxDrawdown;
  final double maxDrawdownPct;

  @override
  List<Object?> get props => [
    count,
    wins,
    losses,
    winRate,
    totalR,
    averageR,
    profitFactor,
    maxDrawdownR,
    longestLosingStreak,
    netPnl,
    fees,
    returnPct,
    balance,
    maxDrawdown,
    maxDrawdownPct,
  ];
}

/// The open position at the cut.
final class ReplayPosition extends Equatable {
  const ReplayPosition({
    required this.side,
    required this.qty,
    required this.avgEntry,
    required this.stop,
    required this.risk,
    required this.unrealized,
    this.take,
  });

  final TradeSide side;
  final int qty;
  final int avgEntry;
  final int stop;
  final int? take;

  /// 1R so far, quote price ticks.
  final int risk;

  /// Marked to the close at the cut, before fees; quote price ticks.
  final int unrealized;

  /// The side of the order that reduces this position.
  OrderSide get closingSide =>
      side == TradeSide.long ? OrderSide.sell : OrderSide.buy;

  @override
  List<Object?> get props => [
    side,
    qty,
    avgEntry,
    stop,
    take,
    risk,
    unrealized,
  ];
}

/// A limit order waiting to fill.
final class ReplayOrder extends Equatable {
  const ReplayOrder({
    required this.id,
    required this.side,
    required this.qty,
    required this.price,
    required this.placed,
    this.stop,
    this.take,
  });

  final int id;
  final OrderSide side;
  final int qty;
  final int price;

  /// Stop and take of an order given while flat.
  final int? stop;
  final int? take;

  /// The cut it was given at.
  final int placed;

  @override
  List<Object?> get props => [id, side, qty, price, stop, take, placed];
}

/// An order the session cancelled by itself.
final class ReplayCancelled extends Equatable {
  const ReplayCancelled({
    required this.id,
    required this.time,
    required this.reason,
  });

  final int id;
  final int time;
  final CancelReason reason;

  @override
  List<Object?> get props => [id, time, reason];
}
