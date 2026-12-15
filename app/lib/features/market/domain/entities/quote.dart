import 'package:equatable/equatable.dart';

import 'package:sandchart_mobile/features/chart/domain/entities/instrument.dart';

/// The 24 h change of one pair.
final class Quote extends Equatable {
  const Quote({required this.id, required this.last, required this.changeBp});

  final InstrumentId id;

  /// Last price in price ticks of the pair's instrument.
  final int last;

  /// 24 h change in basis points: 1.84 % is `184`.
  final int changeBp;

  @override
  List<Object?> get props => [id, last, changeBp];
}
