import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sandchart_chart/sandchart_chart.dart';

import 'package:sandchart_mobile/core/theme/chart_style.dart';
import 'package:sandchart_mobile/core/theme/tokens.dart';
import 'package:sandchart_mobile/features/chart/presentation/bloc/chart_bloc.dart';
import 'package:sandchart_mobile/features/chart/presentation/widgets/chart_feed.dart';
import 'package:sandchart_mobile/features/indicators/presentation/widgets/indicators_layer.dart';

/// The renderer, fed from [ChartBloc]. Owns the [ChartController] so the
/// viewport and crosshair survive every live tick.
class ChartSurface extends StatefulWidget {
  const ChartSurface({
    this.priceLevels = const [],
    this.onSetAlert,
    this.setAlertLabel,
    super.key,
  });

  /// Horizontal markers in price ticks (an alert level).
  final List<int> priceLevels;

  /// Offered while the crosshair shows: an alert at its price, in ticks.
  final ValueChanged<int>? onSetAlert;
  final String? setAlertLabel;

  @override
  State<ChartSurface> createState() => _ChartSurfaceState();
}

class _ChartSurfaceState extends State<ChartSurface> {
  final ChartController _controller = ChartController();

  @override
  void initState() {
    super.initState();
    ChartFeed.apply(null, context.read<ChartBloc>().state, _controller);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => BlocListener<ChartBloc, ChartState>(
    listener: (context, state) {}, // fed in listenWhen, which sees both states
    listenWhen: (prev, cur) {
      ChartFeed.apply(prev, cur, _controller);
      return false;
    },
    child: _withIndicators(
      context,
      Stack(
        children: [
          Positioned.fill(
            child: SandchartChart(
              controller: _controller,
              style: context.chartStyle,
              priceLevels: widget.priceLevels,
              onNeedOlder: () =>
                  context.read<ChartBloc>().add(const ChartOlderRequested()),
            ),
          ),
          if (widget.onSetAlert case final onSetAlert?)
            Positioned(
              left: Spacing.sm,
              bottom: Sizes.timeAxisHeight + Spacing.sm,
              child: ValueListenableBuilder<ChartCrosshair?>(
                valueListenable: _controller.crosshair,
                builder: (context, crosshair, _) => crosshair == null
                    ? const SizedBox.shrink()
                    : FilledButton.tonalIcon(
                        key: const ValueKey('chart-set-alert'),
                        icon: const Icon(Icons.add_alert_outlined),
                        label: Text(widget.setAlertLabel ?? ''),
                        onPressed: () => onSetAlert(crosshair.price.round()),
                      ),
              ),
            ),
        ],
      ),
    ),
  );

  /// Indicators draw over the price area and add their own panes under it,
  /// so they wrap the chart and its price-area buttons.
  Widget _withIndicators(BuildContext context, Widget chart) {
    final state = context.read<ChartBloc>().state;
    final id = state.id;
    if (id == null) return chart;
    return IndicatorsLayer(
      controller: _controller,
      instrument: id,
      timeframe: state.timeframe,
      chart: chart,
    );
  }
}
