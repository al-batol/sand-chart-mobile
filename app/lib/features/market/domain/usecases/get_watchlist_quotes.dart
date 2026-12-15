import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import 'package:sandchart_mobile/core/error/failures.dart';
import 'package:sandchart_mobile/core/usecase/usecase.dart';
import 'package:sandchart_mobile/features/market/domain/entities/quote.dart';
import 'package:sandchart_mobile/features/market/domain/repositories/market_repository.dart';

@injectable
class GetWatchlistQuotes implements UseCase<List<Quote>, NoParams> {
  const GetWatchlistQuotes(this._repository);

  final MarketRepository _repository;

  @override
  Future<Either<Failure, List<Quote>>> call(NoParams params) =>
      _repository.watchlistQuotes();
}
