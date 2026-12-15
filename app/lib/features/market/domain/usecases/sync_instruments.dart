import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import 'package:sandchart_mobile/core/error/failures.dart';
import 'package:sandchart_mobile/core/usecase/usecase.dart';
import 'package:sandchart_mobile/features/market/domain/repositories/market_repository.dart';

/// Downloads the pair list of a data source (`binance`) so search finds new
/// listings. Takes the source name.
@injectable
class SyncInstruments implements UseCase<int, String> {
  const SyncInstruments(this._repository);

  final MarketRepository _repository;

  @override
  Future<Either<Failure, int>> call(String source) =>
      _repository.syncInstruments(source);
}
