import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sandchart_chart/sandchart_chart.dart';

import 'package:sandchart_mobile/core/error/failures.dart';
import 'package:sandchart_mobile/core/theme/chart_style.dart';
import 'package:sandchart_mobile/features/chart/domain/entities/timeframe.dart';
import 'package:sandchart_mobile/features/drawings/domain/usecases/drawing_usecases.dart';
import 'package:sandchart_mobile/features/drawings/presentation/bloc/drawings_bloc.dart';
import 'package:sandchart_mobile/features/drawings/presentation/widgets/drawings_overlay.dart';

import '../../../helpers/pump_app.dart';
import '../../chart/helpers.dart' show btcInstrument;
import '../fake_drawings_repository.dart';
import '../fixtures.dart';

List<CandleData> _walk(int n) {
  final r = math.Random(7);
  final start = DateTime.utc(2026, 12).millisecondsSinceEpoch;
  var price = 4200000;
  return [
    for (var i = 0; i < n; i++)
      () {
        final open = price;
        final close = open + (r.nextInt(4001) - 2000);
        price = close;
        return CandleData(
          time: start + i * 3600000,
          open: open,
          high: math.max(open, close) + r.nextInt(1500),
          low: math.min(open, close) - r.nextInt(1500),
          close: close,
          volume: 1000,
        );
      }(),
  ];
}

const _sizes = {'phone': Size(390, 844), 'tablet': Size(1024, 1366)};

void main() {
  late FakeDrawingsRepository repo;
  late DrawingsBloc bloc;
  late ChartController chart;

  setUp(() {
    repo = FakeDrawingsRepository();
    chart = ChartController()..setCandles(_walk(200), qtyScale: 3);
  });

  tearDown(() => chart.dispose());

  Future<void> pump(
    WidgetTester tester, {
    Brightness brightness = Brightness.dark,
    Size size = const Size(390, 844),
  }) async {
    // Made in the test's zone, so its futures run on pump.
    bloc = DrawingsBloc(
      LoadDrawings(repo),
      ApplyDrawingStep(repo),
      LoadPositionOutcomes(repo),
    );
    addTearDown(bloc.close);
    await tester.pumpThemed(
      Scaffold(
        body: Builder(
          builder: (context) => Stack(
            children: [
              Positioned.fill(
                child: SandchartChart(
                  controller: chart,
                  style: context.chartStyle,
                ),
              ),
              Positioned.fill(
                child: DrawingsOverlay(
                  chart: chart,
                  instrument: btcInstrument,
                  timeframe: Timeframe.h1,
                  bloc: bloc,
                ),
              ),
            ],
          ),
        ),
      ),
      brightness: brightness,
      size: size,
    );
    await tester.pumpAndSettle();
  }

  /// Taps the chart past its double-tap window.
  Future<void> tapChart(WidgetTester tester, Offset at) async {
    await tester.tapAt(at);
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();
  }

  Future<void> pickTool(WidgetTester tester, ToolId id) async {
    await tester.tap(find.byKey(const ValueKey('drawings-tools')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(ValueKey('tool-${id.name}')));
    await tester.pumpAndSettle();
  }

  Map<String, Object?> bodyOf(String id) =>
      jsonDecode(repo.store[id]!.bodyJson) as Map<String, Object?>;

  for (final b in Brightness.values) {
    for (final e in _sizes.entries) {
      testWidgets('${b.name} ${e.key}: draw a line, undo and redo it', (
        tester,
      ) async {
        await pump(tester, brightness: b, size: e.value);
        await pickTool(tester, ToolId.hline);
        expect(find.byKey(const ValueKey('drawings-active-tool')), findsOne);

        await tapChart(tester, const Offset(150, 300));
        expect(repo.store, hasLength(1));
        expect(bodyOf(repo.store.keys.single)['kind'], 'hline');
        // The line is the only point: the tool is put down.
        expect(find.byKey(const ValueKey('drawings-undo')), findsOne);

        await tester.tap(find.byKey(const ValueKey('drawings-undo')));
        await tester.pumpAndSettle();
        expect(repo.store, isEmpty);

        await tester.tap(find.byKey(const ValueKey('drawings-redo')));
        await tester.pumpAndSettle();
        expect(repo.store, hasLength(1));
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('a stored drawing is shown; select, restyle, lock, delete', (
    tester,
  ) async {
    final p = chart.candles[150].close;
    repo.store['h'] = hline('h', p: p);
    await pump(tester);
    expect(bloc.state.drawings, hasLength(1));

    final y = chart.frame.priceToY(p.toDouble());
    await tapChart(tester, Offset(150, y));
    expect(find.byKey(const ValueKey('drawings-selection')), findsOne);

    await tester.tap(find.byKey(const ValueKey('drawing-style')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('drawing-color-3')));
    await tester.pumpAndSettle();
    expect(repo.store['h']!.color, 3);
    await tester.tap(find.byKey(const ValueKey('drawing-dash')));
    await tester.pumpAndSettle();
    expect(repo.store['h']!.dash, isTrue);
    await tester.tapAt(const Offset(10, 10)); // close the sheet
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('drawing-lock')));
    await tester.pumpAndSettle();
    expect(repo.store['h']!.locked, isTrue);
    final delete = tester.widget<IconButton>(
      find.byKey(const ValueKey('drawing-delete')),
    );
    expect(delete.onPressed, isNull);

    await tester.tap(find.byKey(const ValueKey('drawing-lock')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('drawing-delete')));
    await tester.pumpAndSettle();
    expect(repo.store, isEmpty);
    expect(find.byKey(const ValueKey('drawings-selection')), findsNothing);

    // Five steps: colour, dash, lock, unlock, delete.
    expect(bloc.state.undo, hasLength(5));
  });

  testWidgets('a text label asks for its text and is stored with it', (
    tester,
  ) async {
    await pump(tester);
    await pickTool(tester, ToolId.text);
    await tapChart(tester, const Offset(150, 300));
    expect(find.byKey(const ValueKey('drawing-text-field')), findsOne);
    await tester.enterText(
      find.byKey(const ValueKey('drawing-text-field')),
      'Breakout',
    );
    await tester.tap(find.byKey(const ValueKey('drawing-text-save')));
    await tester.pumpAndSettle();
    expect(repo.store, hasLength(1));
    expect(bodyOf(repo.store.keys.single)['text'], 'Breakout');
  });

  testWidgets('a failed save shows a message and the stored list', (
    tester,
  ) async {
    await pump(tester);
    repo.failNextSave = const StorageFailure('disk');
    await pickTool(tester, ToolId.hline);
    await tapChart(tester, const Offset(150, 300));
    expect(repo.store, isEmpty);
    expect(find.byType(SnackBar), findsOne);
    expect(bloc.state.drawings, isEmpty);
  });
}
