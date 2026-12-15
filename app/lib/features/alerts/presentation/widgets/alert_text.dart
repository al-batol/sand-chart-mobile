import 'package:material_ui/material_ui.dart';
import 'package:sandchart_chart/sandchart_chart.dart';

import 'package:sandchart_mobile/core/error/failures.dart';
import 'package:sandchart_mobile/core/router/routes.dart';
import 'package:sandchart_mobile/features/alerts/domain/entities/price_alert.dart';
import 'package:sandchart_mobile/l10n/l10n.dart';

/// Localised words for alerts, in one place.
extension AlertText on BuildContext {
  String alertDirection(AlertDirection d) => switch (d) {
    AlertDirection.above => l10n.alertsDirectionAbove,
    AlertDirection.below => l10n.alertsDirectionBelow,
    AlertDirection.cross => l10n.alertsDirectionCross,
  };

  /// The alert's price, or "Line alert" for a line that has not fired.
  String alertTarget(PriceAlert a) => switch (a.target) {
    PriceTarget(:final price) => formatTicks(price, a.priceScale),
    LineTarget() => l10n.alertsLine,
  };

  /// Notification title of a fired alert.
  String alertFiredTitle(PriceAlert a) {
    final price = formatTicks(a.level ?? 0, a.priceScale);
    final symbol = a.instrument.symbol;
    return switch (a.direction) {
      AlertDirection.above => l10n.alertsNotifyAbove(symbol, price),
      AlertDirection.below => l10n.alertsNotifyBelow(symbol, price),
      AlertDirection.cross => l10n.alertsNotifyCross(symbol, price),
    };
  }

  String alertTime(DateTime t) {
    final local = t.toLocal();
    final m = MaterialLocalizations.of(this);
    return '${m.formatShortMonthDay(local)}, '
        '${m.formatTimeOfDay(TimeOfDay.fromDateTime(local))}';
  }

  String alertFailure(Failure f) => switch (f) {
    InvalidInputFailure() => l10n.alertsErrorRefused,
    ModuleOffFailure() => l10n.alertsErrorModuleOff,
    _ => l10n.alertsErrorGeneric,
  };
}

/// The chart of the alert's pair, marked at [level] (ticks at [scale]).
String alertChartLocation({
  required String source,
  required String symbol,
  required int scale,
  int? level,
}) => AppRoutes.chart(
  symbol,
  AppRoutes.defaultTimeframe,
  source: source,
  level: level == null ? null : formatTicks(level, scale),
);
