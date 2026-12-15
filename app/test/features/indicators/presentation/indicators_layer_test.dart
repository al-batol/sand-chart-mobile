import 'dart:typed_data';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sandchart_chart/sandchart_chart.dart';

import 'package:sandchart_mobile/core/error/failures.dart';
import 'package:sandchart_mobile/core/theme/chart_style.dart';
import 'package:sandchart_mobile/features/chart/domain/entities/instrument.dart';
import 'package:sandchart_mobile/features/chart/domain/entities/timeframe.dart';
import 'package:sandchart_mobile/features/indicators/domain/entities/chart_indicator.dart';
import 'package:sandchart_mobile/features/indicators/domain/entities/indicator_param.dart';
import 'package:sandchart_mobile/features/indicators/domain/repositories/indicators_repository.dart';
import 'package:sandchart_mobile/features/indicators/domain/usecases/catalog_usecases.dart';
import 'package:sandchart_mobile/features/indicators/domain/usecases/chart_indicator_usecases.dart';
import 'package:sandchart_mobile/features/indicators/presentation/cubit/indicators_cubit.dart';
import 'package:sandchart_mobile/features/indicators/presentation/widgets/indicators_layer.dart';

import '../../../helpers/pump_app.dart';
import '../fake_indicators_repository.dart';
import '../fixtures.dart';

const _start = 1700000000000;
const _hour = 3600000;

List<CandleData> _candles(int n) => [
  for (var i = 0; i < n; i++)
    CandleData(
      time: _start + i * _hour,
      open: 4200000 + i * 100,
      high: 4201000 + i * 100,
      low: 4199000 + i * 100,
      close: 4200500 + i * 100,
      volume: 10,
    ),
];

class _Picker implements IndicatorFilePicker {
  @override
  Future<Either<Failure, PickedFile?>> pickWasm() async => const Right(null);
}

void main() {
  late FakeIndicatorsRepository repo;
  late IndicatorsCubit cubit;
  late ChartController controller;

  setUp(() {
    repo = FakeIndicatorsRepository(catalogValue: catalog)
      ..items = [sma20, rsi14]
      ..results = [
        IndicatorResult(
          instance: 'i1',
          firstTime: _start,
          series: [
            ComputedSeries(
              id: 'sma',
              values: Float64List.fromList([
                for (var i = 0; i < 120; i++) 42000 + i.toDouble(),
              ]),
            ),
          ],
        ),
        IndicatorResult(
          instance: 'i2',
          firstTime: _start,
          series: [
            ComputedSeries(
              id: 'rsi',
              values: Float64List.fromList([
                for (var i = 0; i < 120; i++) 30 + (i % 40).toDouble(),
              ]),
            ),
          ],
        ),
      ];
    cubit = IndicatorsCubit(
      LoadIndicatorCatalog(repo),
      LoadChartIndicators(repo),
      SaveChartIndicators(repo),
      NewChartIndicator(repo),
      ComputeIndicators(repo),
      PickIndicatorFile(_Picker(), repo),
      InstallIndicator(repo),
      UninstallIndicator(repo),
    );
    controller = ChartController()..setCandles(_candles(120));
  });

  tearDown(() async {
    await cubit.close();
    controller.dispose();
  });

  Future<void> pump(
    WidgetTester tester, {
    Brightness brightness = Brightness.dark,
    Size size = const Size(390, 844),
    double textScale = 1,
  }) async {
    await tester.pumpThemed(
      MediaQuery.withClampedTextScaling(
        minScaleFactor: textScale,
        maxScaleFactor: textScale,
        child: Scaffold(
          body: BlocProvider.value(
            value: cubit,
            child: Builder(
              builder: (context) => IndicatorsView(
                controller: controller,
                instrument: const InstrumentId.binance('BTCUSDT'),
                timeframe: Timeframe.h1,
                chart: SandchartChart(
                  controller: controller,
                  style: context.chartStyle,
                ),
              ),
            ),
          ),
        ),
      ),
      brightness: brightness,
      size: size,
    );
    await cubit.load();
    await tester.pump(IndicatorsView.settle);
    await tester.pump();
  }

  for (final brightness in Brightness.values) {
    for (final (name, size) in [
      ('phone', const Size(390, 844)),
      ('landscape', const Size(844, 390)),
      ('tablet', const Size(1024, 1366)),
    ]) {
      testWidgets('legend and own pane, $name ${brightness.name}', (
        tester,
      ) async {
        await pump(tester, brightness: brightness, size: size);
        expect(find.byKey(const ValueKey('indicators-open')), findsOneWidget);
        expect(find.textContaining('SMA 20 close'), findsOneWidget);
        expect(find.textContaining('RSI 14'), findsOneWidget);
        expect(find.byKey(const ValueKey('indicator-pane-i2')), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('lays out at text scale 2', (tester) async {
    await pump(tester, textScale: 2);
    expect(tester.takeException(), isNull);
    expect(find.textContaining('RSI 14'), findsOneWidget);
  });

  testWidgets('the legend shows the value at the last bar', (tester) async {
    await pump(tester);
    expect(find.textContaining('  42119'), findsOneWidget);
  });

  testWidgets('hiding removes the pane', (tester) async {
    await pump(tester);
    await cubit.toggleHidden('i2');
    await tester.pump(IndicatorsView.settle);
    await tester.pump();
    expect(find.byKey(const ValueKey('indicator-pane-i2')), findsNothing);
  });

  testWidgets('the sheet adds an indicator', (tester) async {
    repo.items = [];
    await pump(tester);
    await tester.tap(find.byKey(const ValueKey('indicators-open')));
    await tester.pumpAndSettle();
    expect(find.text('No indicators on the chart yet'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('indicator-def-builtin.rsi')));
    await tester.pumpAndSettle();
    expect(cubit.state.items.single.moduleId, 'builtin.rsi');
    expect(repo.items.single.params, {'period': const IntParam(14)});
  });

  testWidgets('the sheet lists installed and failed modules', (tester) async {
    await pump(tester);
    await tester.tap(find.byKey(const ValueKey('indicators-open')));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView), const Offset(0, -600));
    await tester.pumpAndSettle();
    expect(find.text('eGate MTF'), findsOneWidget);
    expect(find.textContaining('Repaints'), findsOneWidget);
  });

  testWidgets('the sheet hides and removes', (tester) async {
    await pump(tester);
    await tester.tap(find.byKey(const ValueKey('indicators-open')));
    await tester.pumpAndSettle();
    final row = find.byKey(const ValueKey('indicator-item-i1'));
    await tester.tap(
      find.descendant(of: row, matching: find.byTooltip('Hide')),
    );
    await tester.pumpAndSettle();
    expect(cubit.state.items.first.hidden, isTrue);
    await tester.tap(
      find.descendant(
        of: find.byKey(const ValueKey('indicator-item-i1')),
        matching: find.byTooltip('Remove from chart'),
      ),
    );
    await tester.pumpAndSettle();
    expect(cubit.state.items.map((i) => i.instance), ['i2']);
  });

  testWidgets('settings validate the range and apply', (tester) async {
    await pump(tester);
    await tester.tap(find.textContaining('SMA 20 close'));
    await tester.pumpAndSettle();
    final field = find.byKey(const ValueKey('param-period-0'));
    expect(field, findsOneWidget);
    await tester.enterText(field, '0');
    await tester.tap(find.byKey(const ValueKey('indicator-apply')));
    await tester.pumpAndSettle();
    expect(find.text('Enter a value from 1 to 500'), findsOneWidget);
    await tester.enterText(field, '50');
    await tester.tap(find.byKey(const ValueKey('color-sma-5')));
    await tester.tap(find.byKey(const ValueKey('indicator-apply')));
    await tester.pumpAndSettle();
    final item = cubit.state.items.first;
    expect(item.params['period'], const IntParam(50));
    expect(item.colors, {'sma': 5});
    expect(find.byKey(const ValueKey('indicator-apply')), findsNothing);
  });

  testWidgets('settings reset to defaults', (tester) async {
    await pump(tester);
    await tester.tap(find.textContaining('SMA 20 close'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Reset to defaults'));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('indicator-apply')));
    await tester.pumpAndSettle();
    expect(cubit.state.items.first.params['period'], const IntParam(14));
  });

  testWidgets('a failed indicator shows a warning chip', (tester) async {
    repo.results = [
      const IndicatorResult(instance: 'i1', error: 'out of fuel'),
    ];
    await pump(tester);
    expect(find.byIcon(Icons.warning_amber), findsOneWidget);
  });

  testWidgets('new bars compute again', (tester) async {
    await pump(tester);
    final before = cubit.state.results;
    repo.results = [];
    controller.prependCandles([
      const CandleData(
        time: _start - _hour,
        open: 1,
        high: 1,
        low: 1,
        close: 1,
        volume: 1,
      ),
    ]);
    await tester.pump(IndicatorsView.settle);
    await tester.pump();
    expect(cubit.state.results, isNot(before));
    expect(cubit.state.results, isEmpty);
  });
}
