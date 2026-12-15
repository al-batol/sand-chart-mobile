import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import 'package:sandchart_mobile/core/error/failures.dart';
import 'package:sandchart_mobile/core/usecase/usecase.dart';
import 'package:sandchart_mobile/features/market/domain/entities/watchlist_item.dart';
import 'package:sandchart_mobile/features/market/domain/repositories/market_repository.dart';

@injectable
class GetWatchlist implements UseCase<List<WatchlistItem>, NoParams> {
  const GetWatchlist(this._repository);

  final MarketRepository _repository;

  @override
  Future<Either<Failure, List<WatchlistItem>>> call(NoParams params) =>
      _repository.watchlist();
}
