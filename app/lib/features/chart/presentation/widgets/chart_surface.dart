import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sandchart_chart/sandchart_chart.dart';

import 'package:sandchart_mobile/core/theme/chart_style.dart';
import 'package:sandchart_mobile/core/theme/tokens.dart';
import 'package:sandchart_mobile/features/chart/presentation/bloc/chart_bloc.dart';
import 'package:sandchart_mobile/features/chart/presentation/widgets/chart_feed.dart';
import 'package:sandchart_mobile/features/drawings/presentation/widgets/drawings_overlay.dart';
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

  /// The renderer with the drawings on top; both share [_controller].
  Widget _chart(BuildContext context) {
    final chart = Stack(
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
        Positioned.fill(
          child: BlocBuilder<ChartBloc, ChartState>(
            buildWhen: (a, b) =>
                a.instrument != b.instrument ||
                a.timeframe != b.timeframe ||
                a.seriesId != b.seriesId ||
                a.candles.length != b.candles.length,
            builder: (context, s) => DrawingsOverlay(
              chart: _controller,
              instrument: s.instrument,
              timeframe: s.timeframe,
              bars: (s.seriesId, s.candles.length),
            ),
          ),
        ),
      ],
    );
    return chart;
  }

  @override
  Widget build(BuildContext context) => BlocListener<ChartBloc, ChartState>(
    listener: (context, state) {}, // fed in listenWhen, which sees both states
    listenWhen: (prev, cur) {
      ChartFeed.apply(prev, cur, _controller);
      return false;
    },
    child: _withIndicators(
      Stack(
        children: [
          Positioned.fill(child: _chart(context)),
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
  /// so they wrap the chart, its drawings and its price-area buttons.
  Widget _withIndicators(Widget chart) => BlocBuilder<ChartBloc, ChartState>(
    buildWhen: (a, b) => a.id != b.id || a.timeframe != b.timeframe,
    builder: (context, s) => switch (s.id) {
      null => chart,
      final id => IndicatorsLayer(
        controller: _controller,
        instrument: id,
        timeframe: s.timeframe,
        chart: chart,
      ),
    },
  );
}
