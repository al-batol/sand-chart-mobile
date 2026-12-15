import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sandchart_chart/sandchart_chart.dart';

import 'package:sandchart_mobile/features/indicators/domain/entities/chart_indicator.dart';
import 'package:sandchart_mobile/features/indicators/domain/entities/indicator.dart';
import 'package:sandchart_mobile/features/indicators/presentation/widgets/indicator_plots.dart';

import '../fixtures.dart';

const _palette = [
  Color(0xFF000001),
  Color(0xFF000002),
  Color(0xFF000003),
  Color(0xFF000004),
  Color(0xFF000005),
];

List<CandleData> _candles(int n) => [
  for (var i = 0; i < n; i++)
    CandleData(
      time: 1000 + i * 10,
      open: 1,
      high: 1,
      low: 1,
      close: 1,
      volume: 1,
    ),
];

void main() {
  test('lowerBoundTime', () {
    final c = _candles(5); // 1000..1040
    expect(lowerBoundTime(c, 0), 0);
    expect(lowerBoundTime(c, 1020), 2);
    expect(lowerBoundTime(c, 1021), 3);
    expect(lowerBoundTime(c, 2000), 5);
  });

  test('aligns values by the first bar time and splits panes', () {
    final plots = buildPlots(
      items: [sma20, rsi14],
      catalog: catalog,
      results: {
        'i1': IndicatorResult(
          instance: 'i1',
          firstTime: 1020,
          series: [
            ComputedSeries(id: 'sma', values: Float64List.fromList([7, 8])),
          ],
        ),
        'i2': IndicatorResult(
          instance: 'i2',
          firstTime: 1000,
          series: [
            ComputedSeries(id: 'rsi', values: Float64List.fromList([50])),
          ],
        ),
      },
      candles: _candles(5),
      palette: _palette,
    );
    expect(plots.map((p) => (p.id, p.pane)), [
      ('i1', PlotPane.price),
      ('i2', PlotPane.own),
    ]);
    final sma = plots[0].series.single;
    expect(sma.offset, 2);
    expect(sma.valueAt(3), 8);
    expect(sma.color, _palette[1]); // module slot
    expect(plots[0].label, 'SMA 20 close');
    expect(plots[1].series.single.color, _palette[3]); // user slot 3
  });

  test('markers move by the offset; hidden and failed are left out', () {
    const marks = ChartIndicator(instance: 'm', moduleId: 'egate.mtf');
    final plots = buildPlots(
      items: [marks, sma20.copyWith(hidden: true), rsi14],
      catalog: catalog,
      results: {
        'm': IndicatorResult(
          instance: 'm',
          firstTime: 1010,
          series: [
            ComputedSeries(
              id: 'buy',
              markers: const [
                IndicatorMarker(index: 2, shape: MarkerShape.up, text: 'B'),
              ],
            ),
          ],
        ),
        'i1': IndicatorResult(
          instance: 'i1',
          series: [ComputedSeries(id: 'sma')],
        ),
        'i2': const IndicatorResult(instance: 'i2', error: 'boom'),
      },
      candles: _candles(5),
      palette: _palette,
    );
    expect(plots, hasLength(1));
    final m = plots.single.series.single.markers.single;
    expect(m.index, 3);
    expect(m.shape, PlotMarkerShape.up);
    expect(m.text, 'B');
  });

  test('bands are kept with their line ids', () {
    const meta = IndicatorMeta(
      id: 'builtin.bollinger',
      name: 'BB',
      version: '1',
      description: '',
      params: [],
      series: [
        SeriesSpec(
          id: 'upper',
          label: 'Upper',
          type: SeriesType.line,
          pane: SeriesPane.price,
          color: 0,
        ),
        SeriesSpec(
          id: 'fill',
          label: 'Fill',
          type: SeriesType.band,
          pane: SeriesPane.price,
          color: 0,
          bandFrom: 'upper',
          bandTo: 'lower',
        ),
      ],
    );
    final plots = buildPlots(
      items: [
        const ChartIndicator(instance: 'b', moduleId: 'builtin.bollinger'),
      ],
      catalog: const IndicatorCatalog(
        indicators: [
          IndicatorDefinition(meta: meta, builtin: true, repaints: false),
        ],
      ),
      results: {
        'b': IndicatorResult(
          instance: 'b',
          firstTime: 1000,
          series: [
            ComputedSeries(id: 'upper', values: Float64List.fromList([1])),
            ComputedSeries(id: 'fill'),
          ],
        ),
      },
      candles: _candles(2),
      palette: _palette,
    );
    final band = plots.single.series.firstWhere((s) => s.kind == PlotKind.band);
    expect((band.bandFrom, band.bandTo), ('upper', 'lower'));
  });

  test('no candles, no plots', () {
    expect(
      buildPlots(
        items: [sma20],
        catalog: catalog,
        results: const {},
        candles: const [],
        palette: _palette,
      ),
      isEmpty,
    );
  });
}
