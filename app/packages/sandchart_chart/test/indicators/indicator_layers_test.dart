import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sandchart_chart/sandchart_chart.dart';

import '../helpers/fixtures.dart';

IndicatorStyle _style({required bool dark}) => IndicatorStyle(
  grid: dark ? const Color(0xFF1E2024) : const Color(0xFFF1F2F4),
  axisText: dark ? const Color(0xFFA1A1A6) : const Color(0xFF5E6168),
  zeroLine: dark ? const Color(0xFF34373D) : const Color(0xFFE1E3E6),
  crosshair: dark ? const Color(0xFF8A8D93) : const Color(0xFF5E6168),
  labelStyle: const TextStyle(fontSize: 11),
);

/// Simple moving average of closes in price units (scale 2), by hand.
Float64List _sma(List<CandleData> c, int n, {double shift = 0}) {
  final out = Float64List(c.length);
  for (var i = 0; i < c.length; i++) {
    if (i + 1 < n) {
      out[i] = double.nan;
      continue;
    }
    var sum = 0.0;
    for (var j = i - n + 1; j <= i; j++) {
      sum += c[j].close;
    }
    out[i] = sum / n / 100 + shift;
  }
  return out;
}

List<IndicatorPlot> _plots(List<CandleData> candles) {
  final mid = _sma(candles, 20);
  return [
    IndicatorPlot(
      id: 'bb',
      label: 'BB 20',
      pane: PlotPane.price,
      series: [
        PlotSeries(
          id: 'upper',
          kind: PlotKind.line,
          color: const Color(0xFF4C8DFF),
          values: _sma(candles, 20, shift: 30),
        ),
        PlotSeries(
          id: 'lower',
          kind: PlotKind.line,
          color: const Color(0xFF4C8DFF),
          values: _sma(candles, 20, shift: -30),
        ),
        PlotSeries(
          id: 'fill',
          kind: PlotKind.band,
          color: const Color(0xFF4C8DFF),
          bandFrom: 'upper',
          bandTo: 'lower',
        ),
        PlotSeries(
          id: 'mid',
          kind: PlotKind.line,
          color: const Color(0xFFFFB74D),
          values: mid,
        ),
        PlotSeries(
          id: 'sig',
          kind: PlotKind.markers,
          color: const Color(0xFFAB47BC),
          markers: const [
            PlotMarker(index: 280, shape: PlotMarkerShape.up, text: 'B'),
            PlotMarker(index: 290, shape: PlotMarkerShape.down, text: 'S'),
            PlotMarker(index: 295, shape: PlotMarkerShape.dot),
          ],
        ),
      ],
    ),
    IndicatorPlot(
      id: 'osc',
      label: 'OSC',
      pane: PlotPane.own,
      series: [
        PlotSeries(
          id: 'hist',
          kind: PlotKind.histogram,
          color: const Color(0xFF26A69A),
          values: Float64List.fromList([
            for (var i = 0; i < candles.length; i++) math.sin(i / 6) * 40,
          ]),
        ),
        PlotSeries(
          id: 'line',
          kind: PlotKind.line,
          color: const Color(0xFFEF5350),
          values: Float64List.fromList([
            for (var i = 0; i < candles.length; i++) math.cos(i / 9) * 30,
          ]),
        ),
      ],
    ),
  ];
}

Future<ChartController> _pump(
  WidgetTester tester, {
  required bool dark,
  Size size = const Size(390, 700),
}) async {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final candles = walk(300);
  final c = ChartController()..setCandles(candles, qtyScale: 3);
  addTearDown(c.dispose);
  final plots = _plots(candles);
  final style = _style(dark: dark);
  await tester.pumpWidget(
    Directionality(
      textDirection: TextDirection.ltr,
      child: MediaQuery(
        data: MediaQueryData(size: size),
        child: RepaintBoundary(
          child: ColoredBox(
            color: testStyle(dark: dark).background,
            child: Column(
              children: [
                Expanded(
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: SandchartChart(
                          controller: c,
                          style: testStyle(dark: dark),
                        ),
                      ),
                      Positioned.fill(
                        child: IndicatorOverlay(
                          controller: c,
                          plots: plots,
                          style: style,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(
                  height: 160,
                  child: IndicatorPane(
                    key: const ValueKey('pane'),
                    controller: c,
                    plot: plots[1],
                    style: style,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
  return c;
}

void main() {
  for (final dark in [false, true]) {
    final theme = dark ? 'dark' : 'light';
    testWidgets('overlay and own pane $theme', (tester) async {
      await _pump(tester, dark: dark);
      await expectLater(
        find.byType(RepaintBoundary).first,
        matchesGoldenFile('../goldens/indicators_$theme.png'),
      );
    });
  }

  testWidgets('dragging the pane pans the chart', (tester) async {
    final c = await _pump(tester, dark: true);
    final before = c.viewport.rightIndex;
    await tester.drag(find.byKey(const ValueKey('pane')), const Offset(80, 0));
    await tester.pumpAndSettle();
    expect(c.viewport.rightIndex, lessThan(before));
  });

  testWidgets('double tap on the pane goes back to the latest bar', (
    tester,
  ) async {
    final c = await _pump(tester, dark: true);
    c.panBy(const Offset(2000, 0));
    expect(c.isAtLatest, isFalse);
    final pane = find.byKey(const ValueKey('pane'));
    await tester.tap(pane);
    await tester.pump(const Duration(milliseconds: 50));
    await tester.tap(pane);
    await tester.pumpAndSettle();
    expect(c.isAtLatest, isTrue);
  });

  testWidgets('the overlay takes no touches', (tester) async {
    final c = await _pump(tester, dark: true);
    final before = c.viewport.rightIndex;
    await tester.dragFrom(const Offset(150, 200), const Offset(120, 0));
    await tester.pumpAndSettle();
    expect(c.viewport.rightIndex, isNot(before));
  });

  testWidgets('the pane follows the crosshair and survives no data', (
    tester,
  ) async {
    final c = await _pump(tester, dark: true);
    c.showCrosshair(c.frame.plot.center);
    await tester.pump();
    c.clear();
    await tester.pump();
    expect(tester.takeException(), isNull);
  });
}
