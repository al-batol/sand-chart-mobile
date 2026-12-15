import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import 'package:sandchart_mobile/core/error/failures.dart';
import 'package:sandchart_mobile/core/usecase/usecase.dart';
import 'package:sandchart_mobile/features/alerts/domain/entities/price_alert.dart';
import 'package:sandchart_mobile/features/alerts/domain/repositories/alert_notifier.dart';

final class NotifyFiredAlertParams {
  const NotifyFiredAlertParams(
    this.alert, {
    required this.title,
    required this.body,
  });

  final PriceAlert alert;
  final String title;
  final String body;
}

/// Shows the OS notification of a fired alert.
@injectable
class NotifyFiredAlert implements UseCase<Unit, NotifyFiredAlertParams> {
  const NotifyFiredAlert(this._notifier);

  final AlertNotifier _notifier;

  @override
  Future<Either<Failure, Unit>> call(NotifyFiredAlertParams params) =>
      _notifier.show(params.alert, title: params.title, body: params.body);
}
