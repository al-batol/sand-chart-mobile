import 'dart:typed_data';

import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sandchart_chart/sandchart_chart.dart';

const _c = Color(0xFF000000);

PlotSeries _line(List<double> v, {int offset = 0, String id = 'l'}) =>
    PlotSeries(
      id: id,
      kind: PlotKind.line,
      color: _c,
      values: Float64List.fromList(v),
      offset: offset,
    );

IndicatorPlot _plot(List<PlotSeries> s) =>
    IndicatorPlot(id: 'i', label: 'X', pane: PlotPane.own, series: s);

void main() {
  group('PlotSeries.valueAt', () {
    test('maps chart indices through the offset', () {
      final s = _line([1, 2, 3], offset: 10);
      expect(s.valueAt(10), 1);
      expect(s.valueAt(12), 3);
      expect(s.valueAt(9), isNaN);
      expect(s.valueAt(13), isNaN);
    });

    test('a negative offset covers bars before the chart', () {
      final s = _line([1, 2, 3], offset: -2);
      expect(s.valueAt(0), 3);
      expect(s.valueAt(1), isNaN);
    });
  });

  group('valueRange', () {
    test('finite values of the visible bars only', () {
      final p = _plot([
        _line([5, double.nan, 1, 9, 100], offset: 0),
      ]);
      expect(valueRange([p], 0, 3), (1.0, 9.0));
      expect(valueRange([p], 1, 1), isNull);
    });

    test('histograms always include zero', () {
      final p = _plot([
        PlotSeries(
          id: 'h',
          kind: PlotKind.histogram,
          color: _c,
          values: Float64List.fromList([2, 3]),
        ),
      ]);
      expect(valueRange([p], 0, 1), (0.0, 3.0));
    });

    test('markers and bands do not count', () {
      final p = _plot([
        _line([4, 6]),
        PlotSeries(
          id: 'm',
          kind: PlotKind.markers,
          color: _c,
          markers: const [PlotMarker(index: 0, shape: PlotMarkerShape.up)],
        ),
      ]);
      expect(valueRange([p], 0, 1), (4.0, 6.0));
    });

    test('clips to the series span', () {
      final p = _plot([
        _line([7, 8], offset: 5),
      ]);
      expect(valueRange([p], 0, 5), (7.0, 7.0));
      expect(valueRange([p], 0, 4), isNull);
    });
  });

  test('formatIndicatorValue', () {
    expect(formatIndicatorValue(double.nan), '–');
    expect(formatIndicatorValue(0), '0');
    expect(formatIndicatorValue(55.236), '55.24');
    expect(formatIndicatorValue(-0.01234), '-0.0123');
    expect(formatIndicatorValue(0.000123), '0.000123');
    expect(formatIndicatorValue(123.45), '123.5');
    expect(formatIndicatorValue(4250), '4250');
    expect(formatIndicatorValue(250000), '250.0k');
    expect(formatIndicatorValue(-3200000), '-3.20M');
    expect(formatIndicatorValue(double.infinity), '∞');
  });

  test('plotValuesAt skips bands and markers', () {
    final p = _plot([
      _line([1, 2], id: 'a'),
      PlotSeries(id: 'b', kind: PlotKind.band, color: _c),
      PlotSeries(
        id: 'h',
        kind: PlotKind.histogram,
        color: _c,
        values: Float64List.fromList([3, 4]),
      ),
    ]);
    final v = plotValuesAt(p, 1);
    expect(v.map((e) => e.$1.id), ['a', 'h']);
    expect(v.map((e) => e.$2), [2.0, 4.0]);
  });

  test('seriesById', () {
    final p = _plot([
      _line([1], id: 'x'),
    ]);
    expect(p.seriesById('x')?.id, 'x');
    expect(p.seriesById('y'), isNull);
  });
}
