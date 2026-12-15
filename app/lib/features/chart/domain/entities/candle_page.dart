import 'package:equatable/equatable.dart';

import 'package:sandchart_mobile/features/chart/domain/entities/candle.dart';
import 'package:sandchart_mobile/features/chart/domain/entities/instrument.dart';

/// One page of candles for a chart, ascending by open time.
final class CandlePage extends Equatable {
  const CandlePage({
    required this.instrument,
    required this.candles,
    required this.atHistoryStart,
    this.warning,
    this.moduleOff,
  });

  final Instrument instrument;
  final List<Candle> candles;

  /// Nothing older exists: scrolling further back loads nothing.
  final bool atHistoryStart;

  /// Set when the exchange failed and the cache was served instead.
  final String? warning;

  /// The id of the pair's module when it is turned off (cache only).
  final String? moduleOff;

  @override
  List<Object?> get props => [
    instrument,
    candles,
    atHistoryStart,
    warning,
    moduleOff,
  ];
}
