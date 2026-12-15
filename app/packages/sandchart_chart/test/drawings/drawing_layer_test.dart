import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sandchart_chart/sandchart_chart.dart';

import '../helpers/fixtures.dart';
import 'tools_test.dart' show theme;

void main() {
  late ChartController chart;
  late DrawingController drawings;
  late List<List<DrawingChange>> steps;

  Future<void> pump(WidgetTester tester) async {
    tester.view.physicalSize = const Size(864, 424);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    chart = ChartController()..setCandles(walk(200), qtyScale: 3);
    drawings = DrawingController(newId: () => 'n${steps.length}')
      ..onCommit = steps.add;
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Stack(
          children: [
            Positioned.fill(
              child: SandchartChart(
                controller: chart,
                style: testStyle(dark: true),
              ),
            ),
            Positioned.fill(
              child: DrawingLayer(
                chart: chart,
                drawings: drawings,
                step: const BarStep.fixed(3600000),
                theme: theme,
              ),
            ),
          ],
        ),
      ),
    );
    await tester.pump();
  }

  setUp(() => steps = []);

  testWidgets(
    'with a tool picked, a tap places a drawing; the chart does not pan',
    (tester) async {
      await pump(tester);
      final view = chart.viewport;
      drawings.selectTool(ToolId.hline);
      await tester.tapAt(const Offset(400, 150));
      await tester.pump();
      expect(steps, hasLength(1));
      expect(steps.single.single.after!.body, isA<HlineBody>());
      expect(chart.viewport, view);
    },
  );

  testWidgets('without a tool, a drag pans the chart and a tap selects', (
    tester,
  ) async {
    await pump(tester);
    final f = chart.frame;
    final y = f.priceToY(chart.candles.last.close.toDouble());
    drawings.setDrawings([
      ChartDrawing(id: 'h', body: HlineBody(chart.candles.last.close)),
    ]);
    final view = chart.viewport;
    await tester.dragFrom(Offset(300, y), const Offset(120, 0));
    await tester.pump();
    expect(chart.viewport, isNot(view));
    expect(steps, isEmpty);
    // The price range follows the bars on screen: find the line again.
    final y2 = chart.frame.priceToY(chart.candles.last.close.toDouble());
    await tester.tapAt(Offset(300, y2));
    // Past the chart's double-tap window.
    await tester.pump(const Duration(milliseconds: 500));
    expect(drawings.selectedId, 'h');
    // Selected, a drag on it moves the line instead of panning.
    final before = chart.viewport;
    await tester.dragFrom(Offset(300, y2), const Offset(0, 40));
    await tester.pump();
    expect(chart.viewport, before);
    expect(steps, hasLength(1));
  });

  testWidgets('paints drawings, a selection and a preview without errors', (
    tester,
  ) async {
    await pump(tester);
    final close = chart.candles.last.close;
    final t = chart.candles[150].time;
    drawings.setDrawings([
      for (final (i, tool) in drawingTools.indexed)
        ChartDrawing(
          id: 'd$i',
          body: tool.create([
            Anchor(t, close),
            Anchor(t + 3600000 * 10, close + 5000),
          ], DrawingCoords.of(chart, const BarStep.fixed(3600000))),
          z: i,
        ),
    ]);
    await tester.pump();
    drawings.select('d0');
    await tester.pump();
    drawings // a tool after the selection was painted
        .selectTool(ToolId.rect);
    final g = await tester.startGesture(const Offset(300, 100));
    await g.moveTo(const Offset(360, 160));
    await tester.pump();
    await g.up();
    await tester.pump(const Duration(milliseconds: 500));
    expect(tester.takeException(), isNull);
  });
}
