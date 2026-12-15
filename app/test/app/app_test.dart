import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sandchart_mobile/app/app.dart';
import 'package:sandchart_mobile/core/router/app_router.dart';
import 'package:sandchart_mobile/core/router/routes.dart';
import 'package:sandchart_mobile/core/theme/palette.dart';
import 'package:sandchart_mobile/core/theme/theme_context.dart';
import 'package:sandchart_mobile/features/alerts/presentation/cubit/alerts_cubit.dart';
import 'package:sandchart_mobile/features/connection/domain/entities/connection_status.dart';
import 'package:sandchart_mobile/features/connection/presentation/cubit/connection_cubit.dart';
import 'package:sandchart_mobile/features/settings/domain/entities/app_settings.dart';
import 'package:sandchart_mobile/features/settings/presentation/cubit/settings_cubit.dart';

class _MockConnectionCubit extends MockCubit<ConnectionStatus>
    implements ConnectionCubit;

class _MockSettingsCubit extends MockCubit<SettingsState>
    implements SettingsCubit;

class _MockAlertsCubit extends MockCubit<AlertsState> implements AlertsCubit;

void main() {
  testWidgets('theme, candle colours and language follow the settings live', (
    tester,
  ) async {
    final connection = _MockConnectionCubit();
    when(() => connection.state).thenReturn(ConnectionStatus.live);
    final alerts = _MockAlertsCubit();
    when(() => alerts.state).thenReturn(const AlertsState());
    final settings = _MockSettingsCubit();
    final changes = StreamController<SettingsState>();
    whenListen(settings, changes.stream, initialState: const SettingsState());

    await tester.pumpWidget(
      SandchartApp(
        connectionCubit: connection,
        settingsCubit: settings,
        alertsCubit: alerts,
        router: createRouter(initialLocation: AppRoutes.settings),
      ),
    );
    await tester.pumpAndSettle();
    BuildContext ctx() => tester.element(find.byType(Scaffold).last);

    expect(Theme.of(ctx()).brightness, Brightness.dark);
    expect(find.text('Settings'), findsWidgets);

    changes.add(
      const SettingsState(
        status: SettingsStatus.ready,
        settings: AppSettings({
          'appearance.theme': 'light',
          'appearance.candles': 'classic',
          'appearance.language': 'ru',
        }),
      ),
    );
    await tester.pumpAndSettle();

    expect(Theme.of(ctx()).brightness, Brightness.light);
    expect(ctx().chartColors.up, Palette.green);
    expect(find.text('Настройки'), findsWidgets);
    await changes.close();
  });
}
