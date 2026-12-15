import 'package:equatable/equatable.dart';

import 'package:sandchart_mobile/features/chart/domain/entities/instrument.dart';

/// A tapped alert notification: open the chart of [instrument] at [level]
/// (ticks at [priceScale]; `null` when there is no level to mark).
final class AlertTap extends Equatable {
  const AlertTap({
    required this.instrument,
    required this.priceScale,
    this.level,
  });

  final InstrumentId instrument;
  final int priceScale;
  final int? level;

  @override
  List<Object?> get props => [instrument, priceScale, level];
}
