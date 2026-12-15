import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sandchart_chart/sandchart_chart.dart';

import 'package:sandchart_mobile/core/theme/chart_style.dart';
import 'package:sandchart_mobile/core/theme/theme_context.dart';
import 'package:sandchart_mobile/core/theme/typography.dart';
import 'package:sandchart_mobile/features/replay/presentation/bloc/replay_bloc.dart';
import 'package:sandchart_mobile/features/replay/presentation/widgets/replay_feed.dart';
import 'package:sandchart_mobile/features/replay/presentation/widgets/trade_overlay.dart';

/// The replay's chart, fed from [ReplayBloc]: the picker's bars, then the
/// revealed bars with the trade overlay. Owns its [ChartController], so the
/// viewport survives every step.
class ReplayChart extends StatefulWidget {
  const ReplayChart({this.onCrosshair, super.key});

  /// The bar under the crosshair (its open time), or `null` when hidden;
  /// the start picker offers "Start here" for it.
  final ValueChanged<int?>? onCrosshair;

  @override
  State<ReplayChart> createState() => _ReplayChartState();
}

class _ReplayChartState extends State<ReplayChart> {
  final ChartController _controller = ChartController();

  @override
  void initState() {
    super.initState();
    ReplayFeed.apply(null, context.read<ReplayBloc>().state, _controller);
    _controller.crosshair.addListener(_onCrosshair);
  }

  void _onCrosshair() =>
      widget.onCrosshair?.call(_controller.crosshair.value?.candle?.time);

  @override
  void dispose() {
    _controller.crosshair.removeListener(_onCrosshair);
    _controller.dispose();
    super.dispose();
  }

  TradeOverlayColors _colors(BuildContext context) {
    final c = context.chartColors;
    final t = context.tradingColors;
    return TradeOverlayColors(
      profit: c.positionProfit,
      risk: c.positionRisk,
      entry: context.colors.primary,
      order: c.crosshair,
      win: t.bullish,
      loss: t.bearish,
      labelText: context.colors.onPrimary,
    );
  }

  @override
  Widget build(BuildContext context) => BlocListener<ReplayBloc, ReplayState>(
    listener: (_, _) {},
    listenWhen: (prev, cur) {
      ReplayFeed.apply(prev, cur, _controller);
      return false;
    },
    child: Stack(
      children: [
        Positioned.fill(
          child: SandchartChart(
            controller: _controller,
            style: context.chartStyle,
            onNeedOlder: () => context.read<ReplayBloc>().add(
              const ReplayOlderStartBarsRequested(),
            ),
          ),
        ),
        Positioned.fill(
          child: IgnorePointer(
            child: BlocBuilder<ReplayBloc, ReplayState>(
              buildWhen: (a, b) =>
                  !identical(a.trades, b.trades) ||
                  a.session?.position != b.session?.position ||
                  a.session?.orders != b.session?.orders,
              builder: (context, state) => RepaintBoundary(
                child: CustomPaint(
                  painter: TradeOverlayPainter(
                    controller: _controller,
                    trades: state.trades,
                    position: state.session?.position,
                    orders: state.session?.orders ?? const [],
                    colors: _colors(context),
                    labelStyle: AppTypography.numeric(context.text.labelSmall!),
                    showClosed: true,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    ),
  );
}
