import 'package:fpdart/fpdart.dart';

import 'package:sandchart_mobile/core/error/failures.dart';
import 'package:sandchart_mobile/features/alerts/domain/entities/price_alert.dart';

abstract interface class AlertsRepository {
  /// Every alert, oldest first: the current list, then the list again after
  /// every change (by this app, by a firing or by another process).
  Stream<Either<Failure, List<PriceAlert>>> watchAlerts();

  /// Alerts as they fire, already stored as inactive with their trigger.
  Stream<PriceAlert> watchFired();

  Future<Either<Failure, PriceAlert>> create(NewAlert alert);

  Future<Either<Failure, PriceAlert>> rearm(String id);

  Future<Either<Failure, Unit>> delete(String id);
}
