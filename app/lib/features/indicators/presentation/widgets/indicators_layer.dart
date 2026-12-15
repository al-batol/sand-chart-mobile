import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sandchart_chart/sandchart_chart.dart';

import 'package:sandchart_mobile/core/di/injection.dart';
import 'package:sandchart_mobile/core/theme/theme_context.dart';
import 'package:sandchart_mobile/core/theme/tokens.dart';
import 'package:sandchart_mobile/core/theme/typography.dart';
import 'package:sandchart_mobile/features/chart/domain/entities/instrument.dart';
import 'package:sandchart_mobile/features/chart/domain/entities/timeframe.dart';
import 'package:sandchart_mobile/features/indicators/domain/entities/chart_indicator.dart';
import 'package:sandchart_mobile/features/indicators/presentation/cubit/indicators_cubit.dart';
import 'package:sandchart_mobile/features/indicators/presentation/widgets/indicator_plots.dart';
import 'package:sandchart_mobile/features/indicators/presentation/widgets/indicators_sheet.dart';
import 'package:sandchart_mobile/l10n/l10n.dart';

/// Builds the [IndicatorStyle] the chart engine draws indicators with, from
/// the theme and the design tokens.
extension IndicatorStyleContext on BuildContext {
  IndicatorStyle get indicatorStyle {
    final c = chartColors;
    return IndicatorStyle(
      grid: c.grid,
      axisText: c.axisText,
      zeroLine: c.axisLine,
      crosshair: c.crosshair,
      labelStyle: AppTypography.numeric(
        text.labelSmall!.copyWith(color: c.axisText),
      ),
    );
  }
}

/// Wraps the chart of the open pair with its indicators: price-pane series
/// over [chart], own panes under it, a legend and the button that opens the
/// indicators sheet. [chart] must draw with [controller] and fill the space
/// it gets (a `SandchartChart`, possibly in a `Stack` with other overlays).
class IndicatorsLayer extends StatefulWidget {
  const IndicatorsLayer({
    required this.controller,
    required this.instrument,
    required this.timeframe,
    required this.chart,
    super.key,
  });

  final ChartController controller;
  final InstrumentId instrument;
  final Timeframe timeframe;
  final Widget chart;

  @override
  State<IndicatorsLayer> createState() => _IndicatorsLayerState();
}

class _IndicatorsLayerState extends State<IndicatorsLayer> {
  late final IndicatorsCubit _cubit = getIt<IndicatorsCubit>()..load();

  @override
  void dispose() {
    _cubit.close().ignore();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => BlocProvider.value(
    value: _cubit,
    child: IndicatorsView(
      controller: widget.controller,
      instrument: widget.instrument,
      timeframe: widget.timeframe,
      chart: widget.chart,
    ),
  );
}

/// Split from [IndicatorsLayer] so widget tests can pump it with a mocked
/// cubit.
class IndicatorsView extends StatefulWidget {
  const IndicatorsView({
    required this.controller,
    required this.instrument,
    required this.timeframe,
    required this.chart,
    super.key,
  });

  final ChartController controller;
  final InstrumentId instrument;
  final Timeframe timeframe;
  final Widget chart;

  /// Wait after the bars change (a page, a new pair) before computing.
  static const Duration settle = Duration(milliseconds: 150);

  /// At most one compute in this time while only the live bar changes.
  static const Duration liveThrottle = Duration(seconds: 2);

  @override
  State<IndicatorsView> createState() => _IndicatorsViewState();
}

class _IndicatorsViewState extends State<IndicatorsView> {
  /// What the indicators were last computed over: (bars, first time, last bar).
  (int, int, CandleData?) _bars = (0, 0, null);
  Timer? _timer;
  DateTime _lastLive = DateTime.fromMillisecondsSinceEpoch(0);

  ChartController get _c => widget.controller;

  @override
  void initState() {
    super.initState();
    _c.addListener(_onChart);
  }

  @override
  void didUpdateWidget(IndicatorsView old) {
    super.didUpdateWidget(old);
    if (old.controller != widget.controller) {
      old.controller.removeListener(_onChart);
      widget.controller.addListener(_onChart);
    }
    if (old.instrument != widget.instrument ||
        old.timeframe != widget.timeframe ||
        old.controller != widget.controller) {
      _bars = (0, 0, null);
      _schedule(IndicatorsView.settle);
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _c.removeListener(_onChart);
    super.dispose();
  }

  (int, int, CandleData?) get _current {
    final candles = _c.candles;
    return candles.isEmpty
        ? (0, 0, null)
        : (candles.length, candles.first.time, candles.last);
  }

  /// The controller also notifies for pan, zoom and crosshair: compute only
  /// when the bars changed, and rarely when only the live bar moved.
  void _onChart() {
    final now = _current;
    if (now == _bars) return;
    final (n, first, last) = now;
    final (n0, first0, last0) = _bars;
    final liveOnly =
        n == n0 && first == first0 && last != null && last.time == last0?.time;
    if (!liveOnly) {
      _schedule(IndicatorsView.settle);
      return;
    }
    final wait =
        IndicatorsView.liveThrottle - DateTime.now().difference(_lastLive);
    if (_timer?.isActive ?? false) return;
    _schedule(wait.isNegative ? Duration.zero : wait);
  }

  void _schedule(Duration wait) {
    _timer?.cancel();
    _timer = Timer(wait, _computeNow);
  }

  void _computeNow() {
    if (!mounted) return;
    final now = _current;
    _bars = now;
    final (n, first, _) = now;
    if (n == 0) return;
    _lastLive = DateTime.now();
    unawaited(
      context.read<IndicatorsCubit>().compute(
        widget.instrument,
        widget.timeframe,
        first,
      ),
    );
  }

  @override
  Widget build(BuildContext context) =>
      BlocConsumer<IndicatorsCubit, IndicatorsState>(
        listenWhen: (a, b) => a.revision != b.revision,
        listener: (context, state) => _computeNow(),
        buildWhen: (a, b) =>
            a.items != b.items ||
            a.catalog != b.catalog ||
            a.results != b.results ||
            a.status != b.status,
        builder: (context, state) {
          final plots = buildPlots(
            items: state.items,
            catalog: state.catalog,
            results: state.results,
            candles: _c.candles,
            palette: context.chartColors.seriesPalette,
          );
          final style = context.indicatorStyle;
          final panes = [
            for (final p in plots)
              if (p.pane == PlotPane.own) p,
          ];
          return LayoutBuilder(
            builder: (context, constraints) {
              final paneHeight = _paneHeight(
                constraints.maxHeight,
                panes.length,
              );
              return Column(
                children: [
                  Expanded(
                    child: Stack(
                      children: [
                        Positioned.fill(child: widget.chart),
                        Positioned.fill(
                          child: IndicatorOverlay(
                            controller: _c,
                            plots: plots,
                            style: style,
                          ),
                        ),
                        Positioned(
                          top: Spacing.xs,
                          left: Spacing.xs,
                          right: Sizes.priceAxisWidth,
                          child: _Legend(
                            controller: _c,
                            state: state,
                            plots: [
                              for (final p in plots)
                                if (p.pane == PlotPane.price) p,
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  for (final p in panes) ...[
                    const Divider(height: Sizes.dividerThickness),
                    SizedBox(
                      height: paneHeight,
                      child: Stack(
                        children: [
                          Positioned.fill(
                            child: IndicatorPane(
                              key: ValueKey('indicator-pane-${p.id}'),
                              controller: _c,
                              plot: p,
                              style: style,
                            ),
                          ),
                          Positioned(
                            top: Spacing.xxs,
                            left: Spacing.xs,
                            right: Sizes.priceAxisWidth,
                            child: _LegendEntry(
                              controller: _c,
                              plot: p,
                              item: _itemOf(state, p.id),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              );
            },
          );
        },
      );

  /// Own panes share at most 45% of the height; one alone gets 25%.
  static double _paneHeight(double available, int panes) {
    if (panes == 0 || !available.isFinite) return 0;
    final total = math.min(available * 0.45, panes * available * 0.25);
    return total / panes;
  }
}

ChartIndicator? _itemOf(IndicatorsState state, String instance) {
  for (final i in state.items) {
    if (i.instance == instance) return i;
  }
  return null;
}

/// The button that opens the indicators sheet, then one entry per price
/// indicator and one warning per failed indicator.
class _Legend extends StatelessWidget {
  const _Legend({
    required this.controller,
    required this.state,
    required this.plots,
  });

  final ChartController controller;
  final IndicatorsState state;
  final List<IndicatorPlot> plots;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final failed = [
      for (final i in state.items)
        if (!i.hidden && (state.results[i.instance]?.failed ?? false)) i,
    ];
    return Wrap(
      spacing: Spacing.xs,
      runSpacing: Spacing.xxs,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        IconButton.filledTonal(
          key: const ValueKey('indicators-open'),
          tooltip: l10n.indicatorsTitle,
          icon: const Icon(Icons.stacked_line_chart),
          onPressed: () => IndicatorsSheet.show(context),
        ),
        for (final p in plots)
          _LegendEntry(
            controller: controller,
            plot: p,
            item: _itemOf(state, p.id),
          ),
        for (final i in failed)
          ActionChip(
            avatar: Icon(Icons.warning_amber, color: context.colors.error),
            label: Text(
              state.metaOf(i)?.name ?? i.moduleId,
              style: context.text.labelSmall,
            ),
            tooltip: l10n.indicatorsComputeFailed(
              state.results[i.instance]?.error ?? '',
            ),
            onPressed: () => IndicatorSettingsSheet.show(context, i),
          ),
      ],
    );
  }
}

/// `● RSI 14  55.23`: name, parameters and the values at the crosshair (or
/// the last bar). Tapping opens the indicator's settings.
class _LegendEntry extends StatelessWidget {
  const _LegendEntry({
    required this.controller,
    required this.plot,
    required this.item,
  });

  final ChartController controller;
  final IndicatorPlot plot;
  final ChartIndicator? item;

  @override
  Widget build(BuildContext context) {
    final style = AppTypography.numeric(context.text.labelSmall!);
    return ValueListenableBuilder<ChartCrosshair?>(
      valueListenable: controller.crosshair,
      builder: (context, cross, _) {
        final index = cross?.index ?? controller.candles.length - 1;
        final values = plotValuesAt(plot, index);
        final item = this.item;
        return Material(
          color: context.colors.surface.withValues(alpha: Opacities.overlay),
          borderRadius: Radii.smAll,
          child: InkWell(
            borderRadius: Radii.smAll,
            onTap: item == null
                ? null
                : () => IndicatorSettingsSheet.show(context, item),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: Spacing.xs,
                vertical: Spacing.xxs,
              ),
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(text: plot.label, style: style),
                    for (final (s, v) in values)
                      TextSpan(
                        text: '  ${formatIndicatorValue(v)}',
                        style: style.copyWith(color: s.color),
                      ),
                  ],
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        );
      },
    );
  }
}
