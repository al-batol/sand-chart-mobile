import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'package:sandchart_mobile/features/alerts/presentation/cubit/alerts_cubit.dart';
import 'package:sandchart_mobile/features/alerts/presentation/widgets/alert_text.dart';
import 'package:sandchart_mobile/l10n/l10n.dart';

/// Placed once above the router (in the app's `builder`): shows the OS
/// notification of every alert that fires, with localised text, and opens
/// the chart at the level when a notification is tapped.
class AlertsListener extends StatelessWidget {
  const AlertsListener({
    required this.onOpenChart,
    required this.child,
    super.key,
  });

  /// Navigates to a route location (the app passes its router's `go`).
  final ValueChanged<String> onOpenChart;
  final Widget child;

  @override
  Widget build(BuildContext context) => BlocListener<AlertsCubit, AlertsState>(
    listenWhen: (a, b) =>
        (b.fired != null && a.fired != b.fired) ||
        (b.tap != null && a.tap != b.tap),
    listener: (context, state) {
      final cubit = context.read<AlertsCubit>();
      if (state.fired case final fired?) {
        unawaited(
          cubit.notify(
            fired,
            title: context.alertFiredTitle(fired),
            body: context.l10n.alertsNotifyBody,
          ),
        );
        cubit.firedHandled();
      }
      if (state.tap case final tap?) {
        cubit.tapHandled();
        onOpenChart(
          alertChartLocation(
            source: tap.instrument.source,
            symbol: tap.instrument.symbol,
            scale: tap.priceScale,
            level: tap.level,
          ),
        );
      }
    },
    child: child,
  );
}
