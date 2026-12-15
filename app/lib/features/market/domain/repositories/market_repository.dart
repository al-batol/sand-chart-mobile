import 'package:fpdart/fpdart.dart';

import 'package:sandchart_mobile/core/error/failures.dart';
import 'package:sandchart_mobile/features/chart/domain/entities/instrument.dart';
import 'package:sandchart_mobile/features/market/domain/entities/quote.dart';
import 'package:sandchart_mobile/features/market/domain/entities/watchlist_item.dart';

abstract interface class MarketRepository {
  /// Refreshes the instrument list of [source] from its provider. Returns how
  /// many instruments are known afterwards.
  Future<Either<Failure, int>> syncInstruments(String source);

  /// Instruments whose symbol contains [query], best match first.
  Future<Either<Failure, List<Instrument>>> search(String query, int limit);

  /// The watchlist in its saved order.
  Future<Either<Failure, List<WatchlistItem>>> watchlist();

  /// Replaces the saved watchlist with [ids], in that order.
  Future<Either<Failure, Unit>> saveWatchlist(List<InstrumentId> ids);

  /// 24 h quotes of the watchlist pairs that have a provider.
  Future<Either<Failure, List<Quote>>> watchlistQuotes();
}
