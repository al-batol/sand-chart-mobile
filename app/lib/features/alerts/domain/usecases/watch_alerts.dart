import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import 'package:sandchart_mobile/core/error/failures.dart';
import 'package:sandchart_mobile/core/usecase/usecase.dart';
import 'package:sandchart_mobile/features/alerts/domain/entities/price_alert.dart';
import 'package:sandchart_mobile/features/alerts/domain/repositories/alerts_repository.dart';

@injectable
class WatchAlerts implements StreamUseCase<List<PriceAlert>, NoParams> {
  const WatchAlerts(this._repository);

  final AlertsRepository _repository;

  @override
  Stream<Either<Failure, List<PriceAlert>>> call(NoParams params) =>
      _repository.watchAlerts();
}
