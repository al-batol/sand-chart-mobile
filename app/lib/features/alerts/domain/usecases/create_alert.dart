import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import 'package:sandchart_mobile/core/error/failures.dart';
import 'package:sandchart_mobile/core/usecase/usecase.dart';
import 'package:sandchart_mobile/features/alerts/domain/entities/price_alert.dart';
import 'package:sandchart_mobile/features/alerts/domain/repositories/alert_notifier.dart';
import 'package:sandchart_mobile/features/alerts/domain/repositories/alerts_repository.dart';

/// Creates an alert. The first time, asks for the notification permission;
/// a refusal does not stop the alert (it still fires in the app).
@injectable
class CreateAlert implements UseCase<PriceAlert, NewAlert> {
  const CreateAlert(this._repository, this._notifier);

  final AlertsRepository _repository;
  final AlertNotifier _notifier;

  @override
  Future<Either<Failure, PriceAlert>> call(NewAlert params) async {
    await _notifier.requestPermission();
    return await _repository.create(params);
  }
}
