import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import 'package:sandchart_mobile/core/error/failures.dart';
import 'package:sandchart_mobile/core/usecase/usecase.dart';
import 'package:sandchart_mobile/features/chart/domain/entities/instrument.dart';
import 'package:sandchart_mobile/features/market/domain/repositories/market_repository.dart';

final class SearchParams extends Equatable {
  const SearchParams(this.query, {this.limit = defaultLimit});

  static const int defaultLimit = 50;

  final String query;
  final int limit;

  @override
  List<Object?> get props => [query, limit];
}

/// Pairs matching a query. A blank query matches nothing, without asking the
/// engine.
@injectable
class SearchInstruments implements UseCase<List<Instrument>, SearchParams> {
  const SearchInstruments(this._repository);

  final MarketRepository _repository;

  @override
  Future<Either<Failure, List<Instrument>>> call(SearchParams params) {
    final query = params.query.trim();
    if (query.isEmpty) return Future.syncValue(const Right([]));
    return _repository.search(query, params.limit);
  }
}
