import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sandchart_chart/sandchart_chart.dart';

import 'helpers/fixtures.dart';

const _sizes = {
  'phone': Size(390, 844),
  'landscape': Size(844, 390),
  'tablet': Size(1024, 1366),
};

Future<ChartController> _pump(
  WidgetTester tester,
  Size size, {
  required bool dark,
  ChartType type = ChartType.candles,
  VolumeMode volume = VolumeMode.overlay,
}) async {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final c = ChartController(chartType: type, volumeMode: volume)
    ..setCandles(walk(300), qtyScale: 3);
  addTearDown(c.dispose);
  await tester.pumpWidget(
    Directionality(
      textDirection: TextDirection.ltr,
      child: MediaQuery(
        data: MediaQueryData(size: size),
        child: RepaintBoundary(
          child: SandchartChart(
            controller: c,
            style: testStyle(dark: dark),
            priceLevels: const [4190000],
          ),
        ),
      ),
    ),
  );
  return c;
}

void main() {
  for (final MapEntry(key: name, value: size) in _sizes.entries) {
    for (final dark in [false, true]) {
      final theme = dark ? 'dark' : 'light';
      testWidgets('candles $name $theme', (tester) async {
        final c = await _pump(tester, size, dark: dark);
        c.showCrosshair(c.frame.plot.center);
        await tester.pump();
        await expectLater(
          find.byType(RepaintBoundary).first,
          matchesGoldenFile('goldens/candles_${name}_$theme.png'),
        );
      });
    }
  }

  for (final type in [
    ChartType.bars,
    ChartType.line,
    ChartType.area,
    ChartType.heikinAshi,
  ]) {
    testWidgets('${type.name} with volume pane', (tester) async {
      await _pump(
        tester,
        const Size(390, 600),
        dark: true,
        type: type,
        volume: VolumeMode.pane,
      );
      await expectLater(
        find.byType(RepaintBoundary).first,
        matchesGoldenFile('goldens/${type.name}_pane_dark.png'),
      );
    });
  }
}
