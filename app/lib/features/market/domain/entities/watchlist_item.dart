import 'package:equatable/equatable.dart';

import 'package:sandchart_mobile/features/chart/domain/entities/instrument.dart';

/// One saved watchlist pair. [instrument] is `null` when the pair is not in
/// the local instrument list (not synced yet, or delisted): the row still
/// shows its symbol, but no price.
final class WatchlistItem extends Equatable {
  const WatchlistItem({required this.id, this.instrument});

  final InstrumentId id;
  final Instrument? instrument;

  @override
  List<Object?> get props => [id, instrument];
}
