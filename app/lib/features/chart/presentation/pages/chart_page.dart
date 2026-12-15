import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sandchart_mobile/core/router/routes.dart';
import 'package:sandchart_mobile/core/widgets/status_views.dart';
import 'package:sandchart_mobile/features/connection/presentation/widgets/connection_indicator.dart';

/// Placeholder until M3 (read-only chart) replaces the body.
class ChartPage extends StatelessWidget {
  const ChartPage({
    required this.symbol,
    required this.timeframe,
    this.source,
    this.level,
    super.key,
  });

  final String symbol;
  final String timeframe;

  /// The pair's engine module; `null` means `binance`.
  final String? source;

  /// A price (decimal string) to mark, from an alert notification.
  final String? level;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text('$symbol · $timeframe'),
      actions: [
        const Center(child: ConnectionIndicator()),
        IconButton(
          tooltip: 'Search pairs',
          icon: const Icon(Icons.search),
          onPressed: () => context.push(AppRoutes.search),
        ),
      ],
    ),
    body: const ComingSoonView(title: 'Chart', milestone: 'M3'),
  );
}
