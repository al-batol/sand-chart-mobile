import 'package:equatable/equatable.dart';

import 'package:sandchart_mobile/features/chart/domain/entities/candle.dart';

/// One event of a live candle subscription.
sealed class LiveUpdate extends Equatable {
  const LiveUpdate();
}

/// The newest candle changed.
final class LiveTick extends LiveUpdate {
  const LiveTick(this.live);

  final LiveCandle live;

  @override
  List<Object?> get props => [live];
}

/// Candles missed while the stream was down, ascending. With [reset] they
/// replace the whole series.
final class LiveBackfill extends LiveUpdate {
  const LiveBackfill({required this.candles, required this.reset});

  final List<Candle> candles;
  final bool reset;

  @override
  List<Object?> get props => [candles, reset];
}

/// The stream broke; the engine reconnects and backfills by itself.
final class LiveDisconnected extends LiveUpdate {
  const LiveDisconnected();

  @override
  List<Object?> get props => const [];
}
