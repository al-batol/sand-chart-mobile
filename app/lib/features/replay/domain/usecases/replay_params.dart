import 'package:equatable/equatable.dart';

import 'package:sandchart_mobile/features/chart/domain/entities/instrument.dart';
import 'package:sandchart_mobile/features/chart/domain/entities/timeframe.dart';
import 'package:sandchart_mobile/features/replay/domain/entities/replay_command.dart';

/// Where a replay starts: exactly at a bar the chart showed ([exact]), or at
/// the first bar at or after a time (a date or a random pick).
final class StartReplayParams extends Equatable {
  const StartReplayParams.atBar(this.id, this.base, this.time) : exact = true;

  const StartReplayParams.near(this.id, this.base, this.time) : exact = false;

  final InstrumentId id;
  final Timeframe base;

  /// Open time of the bar (ms), or the time to start near.
  final int time;
  final bool exact;

  @override
  List<Object?> get props => [id, base, time, exact];
}

final class ReplayStateParams extends Equatable {
  const ReplayStateParams(
    this.timeframe, {
    this.cursor = 0,
    this.tradesFrom = 0,
  });

  final Timeframe timeframe;
  final int cursor;
  final int tradesFrom;

  @override
  List<Object?> get props => [timeframe, cursor, tradesFrom];
}

final class ReplayCommandParams extends Equatable {
  const ReplayCommandParams(this.cut, this.command);

  /// The cut on screen; the engine refuses a command at any other.
  final int cut;
  final ReplayCommand command;

  @override
  List<Object?> get props => [cut, command];
}

final class ReplayAccountParams extends Equatable {
  const ReplayAccountParams({required this.balance, required this.feePpm});

  final int balance;
  final int feePpm;

  @override
  List<Object?> get props => [balance, feePpm];
}

/// A page of bars to pick a start from, ending before [before] when set.
final class StartCandlesParams extends Equatable {
  const StartCandlesParams(this.id, this.timeframe, {this.before});

  final InstrumentId id;
  final Timeframe timeframe;
  final int? before;

  @override
  List<Object?> get props => [id, timeframe, before];
}
