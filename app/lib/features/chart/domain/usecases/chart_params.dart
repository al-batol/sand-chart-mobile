import 'package:equatable/equatable.dart';

import 'package:sandchart_mobile/features/chart/domain/entities/instrument.dart';
import 'package:sandchart_mobile/features/chart/domain/entities/timeframe.dart';

/// Which chart: a pair on a timeframe.
final class ChartParams extends Equatable {
  const ChartParams(this.id, this.timeframe);

  final InstrumentId id;
  final Timeframe timeframe;

  @override
  List<Object?> get props => [id, timeframe];
}

/// The page of [id] on [timeframe] that ends before [before] (ms).
final class OlderCandlesParams extends Equatable {
  const OlderCandlesParams(this.id, this.timeframe, {required this.before});

  final InstrumentId id;
  final Timeframe timeframe;
  final int before;

  @override
  List<Object?> get props => [id, timeframe, before];
}
