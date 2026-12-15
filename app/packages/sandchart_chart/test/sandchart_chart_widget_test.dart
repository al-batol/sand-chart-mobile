import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sandchart_chart/sandchart_chart.dart';

import 'helpers/fixtures.dart';

Future<ChartController> pumpChart(
  WidgetTester tester, {
  bool dark = false,
  Size size = const Size(390, 600),
  List<CandleData>? data,
  ChartType type = ChartType.candles,
  VolumeMode volume = VolumeMode.overlay,
  List<int> levels = const [],
  VoidCallback? onNeedOlder,
}) async {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final c = ChartController(chartType: type, volumeMode: volume)
    ..setCandles(data ?? walk(200), qtyScale: 3);
  addTearDown(c.dispose);
  await tester.pumpWidget(
    Directionality(
      textDirection: TextDirection.ltr,
      child: MediaQuery(
        data: MediaQueryData(size: size),
        child: SandchartChart(
          controller: c,
          style: testStyle(dark: dark),
          priceLevels: levels,
          onNeedOlder: onNeedOlder,
        ),
      ),
    ),
  );
  return c;
}

void main() {
  testWidgets('lays out and shows the latest bars', (tester) async {
    final c = await pumpChart(tester);
    expect(find.byType(SandchartChart), findsOneWidget);
    // The axis fits the price labels (wider than the 64 px minimum here).
    expect(c.frame.priceAxis.width, greaterThan(64));
    expect(c.frame.plot.width + c.frame.priceAxis.width, 390);
    expect(c.frame.last, 199);
    expect(tester.takeException(), isNull);
  });

  testWidgets('drag pans and flings into older bars', (tester) async {
    final c = await pumpChart(tester);
    final right = c.viewport.rightIndex;
    await tester.drag(find.byType(SandchartChart), const Offset(80, 0));
    await tester.pump();
    expect(c.viewport.rightIndex, lessThan(right - 5));
    final afterDrag = c.viewport.rightIndex;
    await tester.fling(find.byType(SandchartChart), const Offset(100, 0), 2000);
    await tester.pumpAndSettle();
    expect(c.viewport.rightIndex, lessThan(afterDrag - 12.5));
  });

  testWidgets('pinch zooms time', (tester) async {
    final c = await pumpChart(tester);
    final center = tester.getCenter(find.byType(SandchartChart));
    final a = await tester.startGesture(
      center - const Offset(40, 0),
      pointer: 11,
    );
    final b = await tester.startGesture(
      center + const Offset(40, 0),
      pointer: 12,
    );
    await tester.pump();
    for (var i = 1; i <= 4; i++) {
      await a.moveBy(const Offset(-10, 0));
      await b.moveBy(const Offset(10, 0));
      await tester.pump();
    }
    await a.up();
    await b.up();
    await tester.pumpAndSettle();
    expect(c.viewport.barWidth, greaterThan(ChartController.defaultBarWidth));
  });

  testWidgets('price axis drag stretches prices, double-tap resets', (
    tester,
  ) async {
    final c = await pumpChart(tester);
    final axis = c.frame.priceAxis.center;
    final g = await tester.startGesture(axis);
    for (var i = 0; i < 5; i++) {
      await g.moveBy(const Offset(0, 20));
      await tester.pump();
    }
    await g.up();
    await tester.pumpAndSettle();
    expect(c.autoScale, isFalse);
    await tester.tapAt(axis);
    await tester.pump(const Duration(milliseconds: 50));
    await tester.tapAt(axis);
    await tester.pumpAndSettle();
    expect(c.autoScale, isTrue);
  });

  testWidgets('time axis drag zooms time', (tester) async {
    final c = await pumpChart(tester);
    final axis = c.frame.timeAxis.center;
    final g = await tester.startGesture(axis);
    for (var i = 0; i < 5; i++) {
      await g.moveBy(const Offset(20, 0));
      await tester.pump();
    }
    await g.up();
    await tester.pumpAndSettle();
    expect(c.viewport.barWidth, greaterThan(ChartController.defaultBarWidth));
  });

  testWidgets('double-tap on the plot returns to the latest bar', (
    tester,
  ) async {
    final c = await pumpChart(tester);
    c.panBy(const Offset(200, 0));
    expect(c.isAtLatest, isFalse);
    final p = c.frame.plot.center;
    await tester.tapAt(p);
    await tester.pump(const Duration(milliseconds: 50));
    await tester.tapAt(p);
    await tester.pumpAndSettle();
    expect(c.isAtLatest, isTrue);
  });

  testWidgets('long-press shows the crosshair, drag moves it, tap hides it', (
    tester,
  ) async {
    final c = await pumpChart(tester);
    final p = c.frame.plot.center;
    final g = await tester.startGesture(p);
    await tester.pump(kLongPressTimeout + const Duration(milliseconds: 50));
    expect(c.crosshair.value, isNotNull);
    final first = c.crosshair.value!.index;
    await g.moveBy(const Offset(-40, 0));
    await tester.pump();
    await g.up();
    await tester.pumpAndSettle();
    expect(c.crosshair.value!.index, lessThan(first!));
    // With the crosshair up, a drag moves it instead of panning.
    final right = c.viewport.rightIndex;
    await tester.dragFrom(p, const Offset(-30, 0));
    await tester.pumpAndSettle();
    expect(c.viewport.rightIndex, right);
    await tester.tapAt(p);
    await tester.pumpAndSettle(kDoubleTapTimeout);
    expect(c.crosshair.value, isNull);
  });

  testWidgets('mouse wheel zooms', (tester) async {
    final c = await pumpChart(tester);
    await tester.sendEventToBinding(
      PointerScrollEvent(
        position: c.frame.plot.center,
        scrollDelta: const Offset(0, -100),
      ),
    );
    await tester.pump();
    expect(c.viewport.barWidth, greaterThan(ChartController.defaultBarWidth));
  });

  testWidgets('onNeedOlder on the widget reaches the controller', (
    tester,
  ) async {
    var calls = 0;
    final c = await pumpChart(
      tester,
      data: walk(120),
      onNeedOlder: () => calls++,
    );
    await tester.pump();
    expect(calls, 1);
    expect(c.onNeedOlder, isNotNull);
  });

  testWidgets('every chart type and volume mode paints without errors', (
    tester,
  ) async {
    for (final type in ChartType.values) {
      for (final v in VolumeMode.values) {
        final c = await pumpChart(tester, type: type, volume: v);
        c.updateLive(c.candles.last.copyWith(close: c.candles.last.close + 5));
        c.showCrosshair(c.frame.plot.center);
        await tester.pump();
        expect(tester.takeException(), isNull, reason: '$type $v');
      }
    }
  });

  testWidgets('an empty chart paints', (tester) async {
    await pumpChart(tester, data: const []);
    expect(tester.takeException(), isNull);
  });

  testWidgets('lays out at text scale 2.0', (tester) async {
    tester.view
      ..physicalSize = const Size(390, 600)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final c = ChartController()..setCandles(walk(100));
    addTearDown(c.dispose);
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: MediaQuery(
          data: const MediaQueryData(
            size: Size(390, 600),
            textScaler: TextScaler.linear(2),
          ),
          child: SandchartChart(controller: c, style: testStyle(dark: true)),
        ),
      ),
    );
    expect(c.frame.priceAxis.width, greaterThan(64));
    expect(tester.takeException(), isNull);
  });
}
