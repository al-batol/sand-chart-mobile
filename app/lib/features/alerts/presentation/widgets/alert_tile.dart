import 'package:material_ui/material_ui.dart';
import 'package:sandchart_chart/sandchart_chart.dart';

import 'package:sandchart_mobile/core/theme/theme_context.dart';
import 'package:sandchart_mobile/core/theme/typography.dart';
import 'package:sandchart_mobile/features/alerts/domain/entities/price_alert.dart';
import 'package:sandchart_mobile/features/alerts/presentation/widgets/alert_text.dart';
import 'package:sandchart_mobile/l10n/l10n.dart';

enum AlertAction { openChart, rearm, delete }

/// One alert: pair, direction and price; fired ones show where and when.
class AlertTile extends StatelessWidget {
  const AlertTile({required this.alert, required this.onAction, super.key});

  final PriceAlert alert;
  final ValueChanged<AlertAction> onAction;

  @override
  Widget build(BuildContext context) {
    final trading = context.tradingColors;
    final (IconData icon, Color color) = switch (alert.direction) {
      AlertDirection.above => (Icons.north_east, trading.bullish),
      AlertDirection.below => (Icons.south_east, trading.bearish),
      AlertDirection.cross => (Icons.swap_vert, context.colors.primary),
    };
    final triggered = alert.triggeredAt;
    final price = alert.triggeredPrice;
    return ListTile(
      leading: Icon(icon, color: alert.active ? color : trading.neutral),
      title: Text.rich(
        TextSpan(
          children: [
            TextSpan(text: '${alert.instrument.symbol}  '),
            TextSpan(
              text: context.alertTarget(alert),
              style: AppTypography.numeric(context.text.titleMedium!),
            ),
          ],
        ),
      ),
      subtitle: Text(
        triggered == null || price == null
            ? context.alertDirection(alert.direction)
            : context.l10n.alertsFiredAt(
                formatTicks(price, alert.priceScale),
                context.alertTime(triggered),
              ),
      ),
      onTap: () => onAction(AlertAction.openChart),
      trailing: PopupMenuButton<AlertAction>(
        tooltip: context.l10n.alertsMenu,
        onSelected: onAction,
        itemBuilder: (context) => [
          PopupMenuItem(
            value: AlertAction.openChart,
            child: Text(context.l10n.alertsOpenChart),
          ),
          if (!alert.active)
            PopupMenuItem(
              value: AlertAction.rearm,
              child: Text(context.l10n.alertsRearm),
            ),
          PopupMenuItem(
            value: AlertAction.delete,
            child: Text(context.l10n.alertsDelete),
          ),
        ],
      ),
    );
  }
}
