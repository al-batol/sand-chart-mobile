import 'package:fpdart/fpdart.dart';

import 'package:sandchart_mobile/core/error/failures.dart';
import 'package:sandchart_mobile/features/alerts/domain/entities/alert_tap.dart';
import 'package:sandchart_mobile/features/alerts/domain/entities/price_alert.dart';

/// The OS notification side of alerts. The data layer implements it with
/// `flutter_local_notifications`.
abstract interface class AlertNotifier {
  /// Asks for the notification permission when the OS needs it. Returns
  /// whether notifications may be shown. Asking again after a refusal does
  /// not show the system prompt again.
  Future<Either<Failure, bool>> requestPermission();

  /// Shows a notification for a fired alert. [title] and [body] come from
  /// presentation (they are localised); tapping it reports the alert's chart
  /// and level on [taps].
  Future<Either<Failure, Unit>> show(
    PriceAlert alert, {
    required String title,
    required String body,
  });

  /// Every notification the user taps, including the one that launched the
  /// app.
  Stream<AlertTap> get taps;
}
