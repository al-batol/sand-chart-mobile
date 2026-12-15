import 'package:equatable/equatable.dart';

import 'package:sandchart_mobile/features/chart/domain/entities/candle.dart';
import 'package:sandchart_mobile/features/chart/domain/entities/instrument.dart';
import 'package:sandchart_mobile/features/chart/domain/entities/timeframe.dart';
import 'package:sandchart_mobile/features/replay/domain/entities/replay_trading.dart';

/// The replay session as a chart of [timeframe] shows it, read from the
/// engine after each start, step or command. Only [bars] from index [from]
/// and [trades] from index [tradesFrom] are sent; the rest is whole.
final class ReplaySnapshot extends Equatable {
  const ReplaySnapshot({
    required this.instrument,
    required this.base,
    required this.timeframe,
    required this.start,
    required this.current,
    required this.cut,
    required this.from,
    required this.bars,
    required this.tradesFrom,
    required this.trades,
    required this.stats,
    required this.balance,
    required this.feePpm,
    required this.free,
    this.atEnd = false,
    this.caughtUp = false,
    this.caughtUpAt,
    this.partial = false,
    this.newerError,
    this.accountLocked = false,
    this.position,
    this.orders = const [],
    this.cancelled = const [],
  });

  final Instrument instrument;

  /// The step resolution: one step reveals one bar of it.
  final Timeframe base;

  /// The timeframe of [bars]: the base or one built from it.
  final Timeframe timeframe;

  /// Index of the bar holding the first replayed base bar.
  final int start;

  /// Index of the last revealed bar.
  final int current;

  /// Close time of the last revealed base bar; commands are given at it.
  final int cut;

  /// No bar is left to reveal.
  final bool atEnd;

  /// The replay reached real time: no more steps or commands.
  final bool caughtUp;
  final int? caughtUpAt;

  /// The last bar is still forming (a timeframe above the base).
  final bool partial;

  /// Newer bars could not be loaded at the last step; the next one retries.
  final String? newerError;
  final int from;
  final List<Candle> bars;
  final int tradesFrom;
  final List<ReplayTrade> trades;
  final ReplayStats stats;

  /// Starting balance, quote price ticks.
  final int balance;

  /// Fee of every fill, parts per million (1000 = 0.1 %).
  final int feePpm;

  /// The balance and fee are fixed: an order was given.
  final bool accountLocked;
  final ReplayPosition? position;
  final List<ReplayOrder> orders;
  final List<ReplayCancelled> cancelled;

  /// Free funds for an order that opens or adds, quote price ticks.
  final int free;

  /// The backtest is over: no step and no command is taken.
  bool get finished => caughtUpAt != null;

  @override
  List<Object?> get props => [
    instrument,
    base,
    timeframe,
    start,
    current,
    cut,
    atEnd,
    caughtUp,
    caughtUpAt,
    partial,
    newerError,
    from,
    bars,
    tradesFrom,
    trades,
    stats,
    balance,
    feePpm,
    accountLocked,
    position,
    orders,
    cancelled,
    free,
  ];
}

/// Why a step until the trade's exit stopped.
enum ReplayStopped { tradeClosed, maxBars, caughtUp, atEnd }

/// The result of a step until the trade's exit.
final class ReplayStepResult extends Equatable {
  const ReplayStepResult({
    required this.cut,
    required this.bars,
    required this.stopped,
  });

  final int cut;
  final int bars;
  final ReplayStopped stopped;

  @override
  List<Object?> get props => [cut, bars, stopped];
}

/// A `.replay` file: the bytes desktop Sandchart reads, and its default name.
final class ReplayFileData extends Equatable {
  const ReplayFileData({required this.name, required this.bytes});

  final String name;
  final List<int> bytes;

  @override
  List<Object?> get props => [name, bytes];
}

/// Whether a chart of [timeframe] can be built from bars of [base], so a
/// replay stepping [base] can show it: `Timeframe::builds_from` of the core.
/// 3d never builds (its grid is the pair's own); a week needs its Monday
/// start on the base's grid; a month builds from any length dividing a day.
bool replayTimeframeBuilds(Timeframe timeframe, Timeframe base) {
  if (timeframe == base) return true;
  if (timeframe == Timeframe.d3) return false;
  final b = base.fixedDuration?.inMilliseconds;
  if (b == null) return false;
  const day = 86400000;
  final t = timeframe.fixedDuration?.inMilliseconds;
  if (t == null) return day % b == 0;
  final offset = timeframe == Timeframe.w1 ? 4 * day : 0;
  return t > b && t % b == 0 && offset % b == 0;
}
