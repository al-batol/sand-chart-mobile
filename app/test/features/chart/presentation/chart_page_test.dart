import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sandchart_chart/sandchart_chart.dart';

import 'package:sandchart_mobile/core/di/injection.dart';
import 'package:sandchart_mobile/core/error/failures.dart';
import 'package:sandchart_mobile/features/chart/domain/entities/timeframe.dart';
import 'package:sandchart_mobile/features/chart/presentation/bloc/chart_bloc.dart';
import 'package:sandchart_mobile/features/chart/presentation/pages/chart_page.dart';
import 'package:sandchart_mobile/features/connection/domain/entities/connection_status.dart';
import 'package:sandchart_mobile/features/connection/presentation/cubit/connection_cubit.dart';
import 'package:sandchart_mobile/features/market/presentation/cubit/watchlist_cubit.dart';
import 'package:sandchart_mobile/features/market/presentation/widgets/watchlist_pane.dart';

import '../../../helpers/pump_app.dart';
import '../../drawings/fake_drawings_repository.dart';
import '../../indicators/fake_indicators_repository.dart';
import '../helpers.dart';

class _MockChartBloc extends MockBloc<ChartEvent, ChartState>
    implements ChartBloc;

class _MockWatchlistCubit extends MockCubit<WatchlistState>
    implements WatchlistCubit;

class _MockConnectionCubit extends MockCubit<ConnectionStatus>
    implements ConnectionCubit;

const _sizes = {
  'phone portrait': Size(390, 844),
  'phone landscape': Size(844, 390),
  'tablet': Size(1024, 1366),
};

void main() {
  late _MockChartBloc bloc;
  late _MockConnectionCubit connection;
  late _MockWatchlistCubit watchlist;

  final readyState = ChartState(
    status: ChartStatus.ready,
    id: btc,
    instrument: btcInstrument,
    candles: [for (var i = 0; i < 60; i++) bar(i, close: 100 + i)],
    seriesId: 1,
    live: LiveStatus.live,
  );

  setUpAll(() => registerFallbackValue(const ChartRetried()));

  tearDown(getIt.reset);

  setUp(() {
    registerFakeDrawingsBloc();
    registerFakeIndicatorsCubit();
    bloc = _MockChartBloc();
    connection = _MockConnectionCubit();
    when(() => connection.state).thenReturn(ConnectionStatus.live);
    watchlist = _MockWatchlistCubit();
    when(() => watchlist.state).thenReturn(const WatchlistState());
    when(() => watchlist.load()).thenAnswer((_) async {});
  });

  Future<void> pump(
    WidgetTester tester,
    ChartState state, {
    Brightness brightness = Brightness.dark,
    Size size = const Size(390, 844),
    double textScale = 1,
    String? level,
    SetAlertCallback? onSetAlert,
  }) async {
    when(() => bloc.state).thenReturn(state);
    await tester.pumpThemed(
      MediaQuery.withClampedTextScaling(
        minScaleFactor: textScale,
        maxScaleFactor: textScale,
        child: MultiBlocProvider(
          providers: [
            BlocProvider<ChartBloc>.value(value: bloc),
            BlocProvider<ConnectionCubit>.value(value: connection),
            BlocProvider<WatchlistCubit>.value(value: watchlist),
          ],
          child: ChartView(level: level, onSetAlert: onSetAlert),
        ),
      ),
      brightness: brightness,
      size: size,
    );
  }

  for (final brightness in Brightness.values) {
    for (final entry in _sizes.entries) {
      testWidgets('ready chart lays out: ${brightness.name}, ${entry.key}', (
        tester,
      ) async {
        await pump(
          tester,
          readyState,
          brightness: brightness,
          size: entry.value,
        );
        expect(find.byType(SandchartChart), findsOneWidget);
        expect(find.text('BTC/USDT · 1h'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('long-press offers an alert at the crosshair price', (
    tester,
  ) async {
    String? price;
    await pump(
      tester,
      readyState,
      onSetAlert: (_, id, p) {
        expect(id, btc);
        price = p;
      },
    );
    expect(find.byKey(const ValueKey('chart-set-alert')), findsNothing);
    await tester.longPress(find.byType(SandchartChart));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('chart-set-alert')));
    // A decimal with the instrument's two price decimals.
    expect(price, matches(RegExp(r'^-?\d+\.\d{2}$')));
  });

  testWidgets('tablets show the watchlist beside the chart', (tester) async {
    await pump(tester, readyState, size: const Size(1366, 1024));
    expect(find.byType(WatchlistPane), findsOneWidget);
  });

  testWidgets('phones do not show the watchlist pane', (tester) async {
    await pump(tester, readyState, size: const Size(844, 390));
    expect(find.byType(WatchlistPane), findsNothing);
  });

  testWidgets('lays out at text scale 2.0', (tester) async {
    await pump(tester, readyState, textScale: 2, size: const Size(844, 390));
    expect(find.byType(SandchartChart), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('loading shows a spinner with the pair in the title', (
    tester,
  ) async {
    await pump(tester, const ChartState(status: ChartStatus.loading, id: btc));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('BTCUSDT · 1h'), findsOneWidget);
  });

  testWidgets('a failure explains itself and retries', (tester) async {
    await pump(
      tester,
      const ChartState(
        status: ChartStatus.failure,
        id: btc,
        failure: ProviderFailure('timeout'),
      ),
    );
    expect(find.text('The chart could not be loaded'), findsOneWidget);
    expect(find.textContaining('exchange did not answer'), findsOneWidget);
    await tester.tap(find.text('Try again'));
    verify(() => bloc.add(any(that: isA<ChartRetried>()))).called(1);
  });

  testWidgets('banner: module off', (tester) async {
    await pump(tester, readyState.copyWith(moduleOff: 'binance'));
    expect(find.textContaining('module is off'), findsOneWidget);
  });

  testWidgets('banner: reconnecting', (tester) async {
    await pump(tester, readyState.copyWith(live: LiveStatus.disconnected));
    expect(find.text('Reconnecting…'), findsOneWidget);
  });

  testWidgets('banner: cached candles', (tester) async {
    await pump(tester, readyState.copyWith(warning: 'rate limited'));
    expect(find.textContaining('saved candles'), findsOneWidget);
  });

  testWidgets('every timeframe is offered and the open one is selected', (
    tester,
  ) async {
    await pump(tester, readyState.copyWith(timeframe: Timeframe.h4));
    final chip = tester.widget<ChoiceChip>(find.byKey(const ValueKey('tf-4h')));
    expect(chip.selected, isTrue);
    expect(find.byType(ChoiceChip), findsNWidgets(Timeframe.values.length));
  });

  testWidgets('an alert level becomes a price marker', (tester) async {
    await pump(tester, readyState, level: '1.25');
    final chart = tester.widget<SandchartChart>(find.byType(SandchartChart));
    expect(chart.priceLevels, [125]);
  });

  testWidgets('scrolling back asks the bloc for older candles', (tester) async {
    await pump(tester, readyState);
    // 60 bars are fewer than the renderer keeps ahead, so it asks by itself.
    await tester.pump();
    verify(() => bloc.add(any(that: isA<ChartOlderRequested>())))
        .called(greaterThanOrEqualTo(1));
  });
}
