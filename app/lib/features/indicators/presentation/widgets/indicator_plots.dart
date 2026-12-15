import 'package:material_ui/material_ui.dart';
import 'package:sandchart_chart/sandchart_chart.dart';

import 'package:sandchart_mobile/features/indicators/domain/entities/chart_indicator.dart';
import 'package:sandchart_mobile/features/indicators/domain/entities/indicator.dart';
import 'package:sandchart_mobile/features/indicators/domain/usecases/chart_indicator_usecases.dart';

/// Index of the first candle with `time >= t` (binary search, candles
/// ascending); `candles.length` when none.
int lowerBoundTime(List<CandleData> candles, int t) {
  var lo = 0;
  var hi = candles.length;
  while (lo < hi) {
    final mid = (lo + hi) >> 1;
    if (candles[mid].time < t) {
      lo = mid + 1;
    } else {
      hi = mid;
    }
  }
  return lo;
}

/// The colour slot of [series] in [item]: the user's choice or the module's.
int colorSlot(ChartIndicator item, SeriesSpec series) =>
    item.colors[series.id] ?? series.color;

/// Turns computed results into what the chart engine draws: one price plot
/// per indicator with price series, one own-pane plot per indicator with own
/// series, in the chart's order. Values are aligned to [candles] by the
/// result's first bar time. Hidden, failed and not yet computed indicators
/// are left out.
List<IndicatorPlot> buildPlots({
  required List<ChartIndicator> items,
  required IndicatorCatalog catalog,
  required Map<String, IndicatorResult> results,
  required List<CandleData> candles,
  required List<Color> palette,
}) {
  final out = <IndicatorPlot>[];
  if (candles.isEmpty || palette.isEmpty) return out;
  for (final item in items) {
    if (item.hidden) continue;
    final meta = catalog.byId(item.moduleId)?.meta;
    final result = results[item.instance];
    if (meta == null || result == null || result.failed) continue;
    final offset = lowerBoundTime(candles, result.firstTime);
    final computed = {for (final s in result.series) s.id: s};
    final label = indicatorLabel(item, meta);
    for (final pane in SeriesPane.values) {
      final series = <PlotSeries>[];
      for (final spec in meta.series) {
        if (spec.pane != pane) continue;
        final color = palette[colorSlot(item, spec) % palette.length];
        final data = computed[spec.id];
        switch (spec.type) {
          case SeriesType.band:
            series.add(
              PlotSeries(
                id: spec.id,
                kind: PlotKind.band,
                color: color,
                bandFrom: spec.bandFrom,
                bandTo: spec.bandTo,
              ),
            );
          case SeriesType.markers:
            if (data == null) continue;
            series.add(
              PlotSeries(
                id: spec.id,
                kind: PlotKind.markers,
                color: color,
                markers: [
                  for (final m in data.markers)
                    PlotMarker(
                      index: offset + m.index,
                      shape: switch (m.shape) {
                        MarkerShape.up => PlotMarkerShape.up,
                        MarkerShape.down => PlotMarkerShape.down,
                        MarkerShape.dot => PlotMarkerShape.dot,
                      },
                      text: m.text,
                    ),
                ],
              ),
            );
          case SeriesType.line || SeriesType.histogram:
            if (data == null) continue;
            series.add(
              PlotSeries(
                id: spec.id,
                kind: spec.type == SeriesType.line
                    ? PlotKind.line
                    : PlotKind.histogram,
                color: color,
                values: data.values,
                offset: offset,
              ),
            );
        }
      }
      if (series.isEmpty) continue;
      out.add(
        IndicatorPlot(
          id: item.instance,
          label: label,
          pane: pane == SeriesPane.price ? PlotPane.price : PlotPane.own,
          series: series,
        ),
      );
    }
  }
  return out;
}
