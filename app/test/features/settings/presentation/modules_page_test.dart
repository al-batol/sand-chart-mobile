import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sandchart_mobile/features/settings/domain/entities/engine_module.dart';
import 'package:sandchart_mobile/features/settings/presentation/cubit/modules_cubit.dart';
import 'package:sandchart_mobile/features/settings/presentation/pages/modules_page.dart';

import '../../../helpers/pump_app.dart';

class _MockModulesCubit extends MockCubit<ModulesState> implements ModulesCubit;

const _binance = EngineModule(
  id: 'binance',
  switchKind: ModuleSwitch.defaultOn,
  enabled: true,
  cachedCandles: 1500,
  hosts: [
    ModuleHost(
      scheme: 'https',
      name: 'data-api.binance.vision',
      port: 443,
      role: HostRole.primary,
      purpose: 'market_data',
    ),
    ModuleHost(
      scheme: 'wss',
      name: 'stream.binance.com',
      port: 9443,
      role: HostRole.fallback,
      purpose: 'live_candles',
    ),
  ],
  sources: ['binance'],
);

const _updates = EngineModule(
  id: 'updates',
  switchKind: ModuleSwitch.fixed,
  enabled: true,
  cachedCandles: 0,
  hosts: [
    ModuleHost(
      scheme: 'https',
      name: 'github.com',
      port: 443,
      role: HostRole.primary,
      purpose: 'update_check',
    ),
  ],
  sources: [],
);

void main() {
  late _MockModulesCubit cubit;

  setUp(() {
    cubit = _MockModulesCubit();
    when(() => cubit.load()).thenAnswer((_) async {});
    when(() => cubit.setEnabled(any(), enabled: any(named: 'enabled')))
        .thenAnswer((_) async {});
    when(() => cubit.clearData(any())).thenAnswer((_) async {});
  });

  void ready(List<EngineModule> modules) => when(() => cubit.state)
      .thenReturn(ModulesState(status: ModulesStatus.ready, modules: modules));

  Widget view() => BlocProvider<ModulesCubit>.value(
    value: cubit,
    child: const ModulesView(),
  );

  for (final brightness in Brightness.values) {
    testWidgets('lists modules and hosts (${brightness.name})', (tester) async {
      ready(const [_binance, _updates]);
      await tester.pumpThemed(view(), brightness: brightness);
      expect(find.text('Binance spot'), findsOneWidget);
      expect(find.text('1,500 cached candles'), findsOneWidget);
      expect(find.text('https://data-api.binance.vision'), findsOneWidget);
      expect(find.text('wss://stream.binance.com:9443'), findsOneWidget);
      expect(find.text('Live candles · fallback'), findsOneWidget);
      expect(find.text('App updates'), findsOneWidget);
      expect(find.text('Always on'), findsOneWidget);
    });
  }

  testWidgets('a fixed module cannot be switched; others can', (tester) async {
    ready(const [_binance, _updates]);
    await tester.pumpThemed(view());
    final switches = tester.widgetList<SwitchListTile>(
      find.byType(SwitchListTile),
    );
    expect(switches.map((s) => s.onChanged != null), [true, false]);
    await tester.tap(find.text('Binance spot'));
    verify(() => cubit.setEnabled('binance', enabled: false)).called(1);
  });

  testWidgets('clear is off while the module is on', (tester) async {
    ready(const [_binance]);
    await tester.pumpThemed(view());
    final button = tester.widget<TextButton>(
      find.ancestor(
        of: find.text('Clear cached data'),
        matching: find.byWidgetPredicate((w) => w is TextButton),
      ),
    );
    expect(button.onPressed, isNull);
    expect(find.text('Turn the module off to clear its data.'), findsOneWidget);
  });

  testWidgets('clearing asks first', (tester) async {
    ready([_binance.copyWith(enabled: false)]);
    await tester.pumpThemed(view());
    await tester.tap(find.text('Clear cached data'));
    await tester.pumpAndSettle();
    expect(find.text('Clear Binance spot data?'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    verifyNever(() => cubit.clearData(any()));

    await tester.tap(find.text('Clear cached data'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Clear cached data'));
    await tester.pumpAndSettle();
    verify(() => cubit.clearData('binance')).called(1);
  });

  testWidgets('a cleared notice shows a snack bar', (tester) async {
    whenListen(
      cubit,
      Stream.value(
        const ModulesState(
          status: ModulesStatus.ready,
          modules: [_binance],
          notice: DataCleared(1500),
        ),
      ),
      initialState: const ModulesState(
        status: ModulesStatus.ready,
        modules: [_binance],
      ),
    );
    await tester.pumpThemed(view());
    await tester.pump();
    expect(find.text('1,500 candles deleted'), findsOneWidget);
  });

  testWidgets('loading view', (tester) async {
    when(() => cubit.state)
        .thenReturn(const ModulesState(status: ModulesStatus.loading));
    await tester.pumpThemed(view());
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('failure view retries', (tester) async {
    when(() => cubit.state)
        .thenReturn(const ModulesState(status: ModulesStatus.failure));
    await tester.pumpThemed(view());
    await tester.tap(find.text('Try again'));
    verify(() => cubit.load()).called(1);
  });

  testWidgets('Russian plural forms', (tester) async {
    ready([_binance.copyWith(cachedCandles: 3)]);
    await tester.pumpThemed(view(), locale: const Locale('ru'));
    await tester.pumpAndSettle();
    expect(find.text('3 свечи в кэше'), findsOneWidget);
  });

  for (final size in const [Size(390, 844), Size(844, 390), Size(1024, 1366)]) {
    testWidgets('lays out at 2x text on $size', (tester) async {
      ready(const [_binance, _updates]);
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpThemed(view(), size: size);
      expect(tester.takeException(), isNull);
    });
  }
}
