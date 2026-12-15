import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import 'package:sandchart_mobile/core/error/failures.dart';
import 'package:sandchart_mobile/core/usecase/usecase.dart';
import 'package:sandchart_mobile/features/alerts/domain/entities/price_alert.dart';
import 'package:sandchart_mobile/features/alerts/domain/repositories/alerts_repository.dart';

/// Arms a fired alert again; it fires on the next crossing from now on.
@injectable
class RearmAlert implements UseCase<PriceAlert, String> {
  const RearmAlert(this._repository);

  final AlertsRepository _repository;

  @override
  Future<Either<Failure, PriceAlert>> call(String id) => _repository.rearm(id);
}
