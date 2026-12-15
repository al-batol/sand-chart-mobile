import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import 'package:sandchart_mobile/core/error/failures.dart';
import 'package:sandchart_mobile/core/usecase/usecase.dart';
import 'package:sandchart_mobile/features/alerts/domain/entities/price_alert.dart';
import 'package:sandchart_mobile/features/alerts/domain/repositories/alerts_repository.dart';

/// Alerts as they fire, for the notification and the in-app banner.
@injectable
class WatchFiredAlerts implements StreamUseCase<PriceAlert, NoParams> {
  const WatchFiredAlerts(this._repository);

  final AlertsRepository _repository;

  @override
  Stream<Either<Failure, PriceAlert>> call(NoParams params) =>
      _repository.watchFired().map(Right.new);
}
