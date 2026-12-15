import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import 'package:sandchart_mobile/core/engine/bridge_failure.dart';
import 'package:sandchart_mobile/core/error/failures.dart';
import 'package:sandchart_mobile/features/chart/domain/entities/instrument.dart';
import 'package:sandchart_mobile/features/market/data/datasources/market_engine_data_source.dart';
import 'package:sandchart_mobile/features/market/data/models/market_mappers.dart';
import 'package:sandchart_mobile/features/market/domain/entities/quote.dart';
import 'package:sandchart_mobile/features/market/domain/entities/watchlist_item.dart';
import 'package:sandchart_mobile/features/market/domain/repositories/market_repository.dart';

@LazySingleton(as: MarketRepository)
class MarketRepositoryImpl implements MarketRepository {
  MarketRepositoryImpl(this._source) : _clock = DateTime.now;

  /// For tests: a fixed clock.
  MarketRepositoryImpl.withClock(this._source, this._clock);

  /// The pair list changes rarely and is a large download: refresh a source
  /// at most once per [syncInterval] per app run.
  static const Duration syncInterval = Duration(hours: 6);

  final MarketDataSource _source;
  final DateTime Function() _clock;
  final Map<String, (DateTime, int)> _synced = {};

  Future<Either<Failure, T>> _guard<T>(Future<T> Function() call) async {
    try {
      return Right(await call());
    } on Object catch (e) {
      return Left(failureFromError(e));
    }
  }

  @override
  Future<Either<Failure, int>> syncInstruments(String source) async {
    final now = _clock();
    final last = _synced[source];
    if (last != null && now.difference(last.$1) < syncInterval) {
      return Right(last.$2);
    }
    final result = await _guard(() => _source.syncInstruments(source));
    result.map((n) => _synced[source] = (now, n));
    return result;
  }

  @override
  Future<Either<Failure, List<Instrument>>> search(String query, int limit) =>
      _guard(() async {
        final rows = await _source.search(query, limit);
        return [for (final r in rows) MarketMappers.instrument(r)];
      });

  @override
  Future<Either<Failure, List<WatchlistItem>>> watchlist() => _guard(() async {
    final rows = await _source.watchlist();
    return [for (final r in rows) MarketMappers.watchlistItem(r)];
  });

  @override
  Future<Either<Failure, Unit>> saveWatchlist(List<InstrumentId> ids) => _guard(
    () async {
      await _source.setWatchlist([for (final id in ids) MarketMappers.key(id)]);
      return unit;
    },
  );

  @override
  Future<Either<Failure, List<Quote>>> watchlistQuotes() => _guard(() async {
    final rows = await _source.watchlistQuotes();
    return [for (final r in rows) MarketMappers.quote(r)];
  });
}
