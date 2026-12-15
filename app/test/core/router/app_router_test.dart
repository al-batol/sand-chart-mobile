import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import 'package:sandchart_mobile/app/app.dart';
import 'package:sandchart_mobile/core/di/injection.dart';
import 'package:sandchart_mobile/core/router/app_router.dart';
import 'package:sandchart_mobile/core/router/routes.dart';
import 'package:sandchart_mobile/features/alerts/presentation/cubit/alerts_cubit.dart';
import 'package:sandchart_mobile/features/connection/domain/entities/connection_status.dart';
import 'package:sandchart_mobile/features/connection/presentation/cubit/connection_cubit.dart';
import 'package:sandchart_mobile/features/market/presentation/cubit/watchlist_cubit.dart';
import 'package:sandchart_mobile/features/settings/presentation/cubit/settings_cubit.dart';

import '../../features/chart/fake_chart_repository.dart';

class _MockConnectionCubit extends MockCubit<ConnectionStatus>
    implements ConnectionCubit;

class _MockWatchlistCubit extends MockCubit<WatchlistState>
    implements WatchlistCubit;

class _MockSettingsCubit extends MockCubit<SettingsState>
    implements SettingsCubit;

class _MockAlertsCubit extends MockCubit<AlertsState> implements AlertsCubit;

void main() {
  late _MockAlertsCubit alerts;
  late _MockConnectionCubit connection;
  late _MockWatchlistCubit watchlist;
  late _MockSettingsCubit settings;

  tearDown(getIt.reset);

  setUp(() {
    registerFakeChartBloc();
    connection = _MockConnectionCubit();
    when(() => connection.state).thenReturn(ConnectionStatus.live);
    alerts = _MockAlertsCubit();
    when(() => alerts.state).thenReturn(const AlertsState());
    settings = _MockSettingsCubit();
    when(() => settings.state).thenReturn(const SettingsState());
    watchlist = _MockWatchlistCubit();
    when(() => watchlist.state)
        .thenReturn(const WatchlistState(status: WatchlistStatus.ready));
  });

  Future<void> pumpApp(
    WidgetTester tester, {
    String? at,
    Size size = const Size(390, 844),
  }) async {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      BlocProvider<WatchlistCubit>.value(
        value: watchlist,
        child: SandchartApp(
          connectionCubit: connection,
          settingsCubit: settings,
          alertsCubit: alerts,
          router: createRouter(initialLocation: at),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('/ opens the default chart', (tester) async {
    await pumpApp(tester);
    expect(find.text('BTC/USDT · 1h'), findsOneWidget);
    expect(find.text('Live'), findsOneWidget);
  });

  test('chart paths carry optional source and level', () {
    expect(AppRoutes.chart('BTCUSDT', '1h'), '/chart/BTCUSDT/1h');
    expect(
      AppRoutes.chart('MY/DATA', '1M', source: 'csv', level: '42000.5'),
      '/chart/MY%2FDATA/1M?source=csv&level=42000.5',
    );
  });

  testWidgets('chart path parameters reach the page', (tester) async {
    await pumpApp(tester, at: AppRoutes.chart('ETHUSDT', '4h'));
    expect(find.text('ETH/USDT · 4h'), findsOneWidget);
  });

  testWidgets('tabs switch branches', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    expect(find.text('Modules and hosts'), findsOneWidget);
    await tester.tap(find.text('Watchlist').last);
    await tester.pumpAndSettle();
    expect(find.text('Your watchlist is empty'), findsOneWidget);
  });

  testWidgets('tablet landscape shows the rail', (tester) async {
    await pumpApp(tester, size: const Size(1366, 1024));
    expect(find.byType(NavigationRail), findsOneWidget);
  });
}
