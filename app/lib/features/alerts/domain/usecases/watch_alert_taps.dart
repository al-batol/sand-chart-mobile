import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import 'package:sandchart_mobile/core/error/failures.dart';
import 'package:sandchart_mobile/core/usecase/usecase.dart';
import 'package:sandchart_mobile/features/alerts/domain/entities/alert_tap.dart';
import 'package:sandchart_mobile/features/alerts/domain/repositories/alert_notifier.dart';

/// Tapped alert notifications, to open the chart at the level.
@injectable
class WatchAlertTaps implements StreamUseCase<AlertTap, NoParams> {
  const WatchAlertTaps(this._notifier);

  final AlertNotifier _notifier;

  @override
  Stream<Either<Failure, AlertTap>> call(NoParams params) =>
      _notifier.taps.map(Right.new);
}
