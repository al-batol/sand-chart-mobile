import 'package:equatable/equatable.dart';

import 'package:sandchart_mobile/features/chart/domain/entities/instrument.dart';
import 'package:sandchart_mobile/features/chart/domain/entities/timeframe.dart';

/// The chart opened last, shared with desktop through the engine settings.
final class LastChart extends Equatable {
  const LastChart({
    required this.id,
    required this.timeframe,
    required this.restore,
  });

  /// `null` when no chart was opened yet.
  final InstrumentId? id;
  final Timeframe timeframe;

  /// The user's "open the last chart at start" setting.
  final bool restore;

  @override
  List<Object?> get props => [id, timeframe, restore];
}
