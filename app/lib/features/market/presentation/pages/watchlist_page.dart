import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:sandchart_mobile/core/layout/responsive_builder.dart';
import 'package:sandchart_mobile/core/router/routes.dart';
import 'package:sandchart_mobile/features/chart/domain/entities/instrument.dart';
import 'package:sandchart_mobile/features/connection/presentation/widgets/connection_indicator.dart';
import 'package:sandchart_mobile/features/market/presentation/cubit/watchlist_cubit.dart';
import 'package:sandchart_mobile/features/market/presentation/widgets/watchlist_pane.dart';
import 'package:sandchart_mobile/l10n/l10n.dart';

/// The watchlist tab. Uses the app-wide `WatchlistCubit`.
class WatchlistPage extends StatelessWidget {
  const WatchlistPage({super.key});

  /// Opens the pair's chart on the timeframe of the last opened chart.
  static Future<void> openChart(BuildContext context, InstrumentId id) async {
    final tf = await context.read<WatchlistCubit>().chartTimeframe(
      fallback: AppRoutes.defaultTimeframe,
    );
    if (!context.mounted) return;
    context.go(
      AppRoutes.chart(
        id.symbol,
        tf,
        source: id.source == InstrumentId.defaultSource ? null : id.source,
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(context.l10n.marketWatchlistTitle),
      actions: [
        const Center(child: ConnectionIndicator()),
        IconButton(
          tooltip: context.l10n.marketAddPairs,
          icon: const Icon(Icons.add),
          onPressed: () => addPairFromSearch(context),
        ),
      ],
    ),
    body: MaxWidthBox(
      child: WatchlistPane(onSelect: (id) => openChart(context, id)),
    ),
  );
}
