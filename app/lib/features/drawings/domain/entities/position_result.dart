import 'package:equatable/equatable.dart';

/// A position drawing whose outcome is asked for; ticks at the pair's scale.
final class PositionQuery extends Equatable {
  const PositionQuery({
    required this.drawingId,
    required this.long,
    required this.entryTime,
    required this.entryPrice,
    required this.stop,
    required this.take,
    required this.endTime,
  });

  final String drawingId;
  final bool long;
  final int entryTime;
  final int entryPrice;
  final int stop;
  final int take;
  final int endTime;

  @override
  List<Object?> get props => [
    drawingId,
    long,
    entryTime,
    entryPrice,
    stop,
    take,
    endTime,
  ];
}

enum PositionResultStatus { open, take, stop }

/// What happened to a position over the cached bars of one timeframe.
final class PositionResult extends Equatable {
  const PositionResult({
    required this.drawingId,
    required this.status,
    this.exitTime,
    this.ambiguous = false,
    this.r = 0,
  });

  final String drawingId;
  final PositionResultStatus status;

  /// Open time of the deciding bar; null while open.
  final int? exitTime;

  /// The deciding bar touched both stop and take (counted as a stop).
  final bool ambiguous;

  /// Result in R.
  final double r;

  @override
  List<Object?> get props => [drawingId, status, exitTime, ambiguous, r];
}
