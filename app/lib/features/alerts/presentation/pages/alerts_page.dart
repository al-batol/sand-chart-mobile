import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:sandchart_mobile/core/layout/breakpoints.dart';
import 'package:sandchart_mobile/core/layout/responsive_builder.dart';
import 'package:sandchart_mobile/core/theme/theme_context.dart';
import 'package:sandchart_mobile/core/theme/tokens.dart';
import 'package:sandchart_mobile/core/widgets/status_views.dart';
import 'package:sandchart_mobile/features/alerts/domain/entities/price_alert.dart';
import 'package:sandchart_mobile/features/alerts/presentation/cubit/alerts_cubit.dart';
import 'package:sandchart_mobile/features/alerts/presentation/widgets/alert_text.dart';
import 'package:sandchart_mobile/features/alerts/presentation/widgets/alert_tile.dart';
import 'package:sandchart_mobile/features/alerts/presentation/widgets/create_alert_sheet.dart';
import 'package:sandchart_mobile/l10n/l10n.dart';

/// The alerts tab: active and triggered alerts, create, re-arm and delete.
/// Reads the app-wide [AlertsCubit].
class AlertsPage extends StatelessWidget {
  const AlertsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.navAlerts)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _create(context),
        icon: const Icon(Icons.add_alert_outlined),
        label: Text(l10n.alertsNew),
      ),
      body: BlocBuilder<AlertsCubit, AlertsState>(
        builder: (context, state) => switch (state.status) {
          AlertsStatus.initial || AlertsStatus.loading => const LoadingView(),
          AlertsStatus.failure when state.alerts.isEmpty => ErrorView(
            message: l10n.alertsErrorGeneric,
          ),
          _ when state.alerts.isEmpty => MessageView(
            icon: Icons.notifications_none,
            title: l10n.alertsEmptyTitle,
            message: l10n.alertsEmptyMessage,
          ),
          _ => _AlertList(state: state),
        },
      ),
    );
  }

  static Future<void> _create(BuildContext context) => CreateAlertSheet.show(
    context,
    onSubmit: context.read<AlertsCubit>().create,
  );
}

class _AlertList extends StatelessWidget {
  const _AlertList({required this.state});

  final AlertsState state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final active = state.active;
    final triggered = state.triggered;
    return MaxWidthBox(
      child: ListView(
        padding: const EdgeInsets.only(
          bottom: Sizes.minTouchTarget + Spacing.xxl, // room for the FAB
        ),
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(
              context.pageMargin,
              Spacing.sm,
              context.pageMargin,
              Spacing.sm,
            ),
            child: Text(
              l10n.alertsBackgroundNote,
              style: context.text.bodySmall?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
          ),
          if (active.isNotEmpty) ...[
            _Header(l10n.alertsActive),
            for (final a in active) _tile(context, a),
          ],
          if (triggered.isNotEmpty) ...[
            _Header(l10n.alertsTriggered),
            for (final a in triggered) _tile(context, a),
          ],
        ],
      ),
    );
  }

  Widget _tile(BuildContext context, PriceAlert a) => AlertTile(
    key: ValueKey(a.id),
    alert: a,
    onAction: (action) => _act(context, a, action),
  );

  static Future<void> _act(
    BuildContext context,
    PriceAlert a,
    AlertAction action,
  ) async {
    final cubit = context.read<AlertsCubit>();
    final messenger = ScaffoldMessenger.of(context);
    switch (action) {
      case AlertAction.openChart:
        context.go(
          alertChartLocation(
            source: a.instrument.source,
            symbol: a.instrument.symbol,
            scale: a.priceScale,
            level: a.level,
          ),
        );
        return;
      case AlertAction.rearm:
        final failure = await cubit.rearm(a.id);
        if (failure != null && context.mounted) {
          messenger.showSnackBar(
            SnackBar(content: Text(context.alertFailure(failure))),
          );
        }
      case AlertAction.delete:
        final failure = await cubit.delete(a.id);
        if (!context.mounted) return;
        messenger.showSnackBar(
          SnackBar(
            content: Text(
              failure == null
                  ? context.l10n.alertsDeleted
                  : context.alertFailure(failure),
            ),
          ),
        );
    }
  }
}

class _Header extends StatelessWidget {
  const _Header(this.label);

  final String label;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.fromLTRB(
      context.pageMargin,
      Spacing.lg,
      context.pageMargin,
      Spacing.xs,
    ),
    child: Text(
      label,
      style: context.text.titleSmall?.copyWith(color: context.colors.primary),
    ),
  );
}
