import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sandchart_mobile/core/error/failures.dart';
import 'package:sandchart_mobile/features/settings/domain/entities/app_settings.dart';
import 'package:sandchart_mobile/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:sandchart_mobile/features/settings/presentation/pages/settings_page.dart';
import 'package:sandchart_mobile/features/settings/presentation/theme_mapping.dart';

import '../../../helpers/pump_app.dart';

class _MockSettingsCubit extends MockCubit<SettingsState>
    implements SettingsCubit;

void main() {
  late _MockSettingsCubit cubit;

  setUpAll(() => registerFallbackValue(const SettingUpdate('k', 'v')));

  setUp(() {
    cubit = _MockSettingsCubit();
    when(() => cubit.state)
        .thenReturn(const SettingsState(status: SettingsStatus.ready));
    when(() => cubit.set(any())).thenAnswer((_) async {});
  });

  Widget page() => BlocProvider<SettingsCubit>.value(
    value: cubit,
    child: const SettingsPage(),
  );

  bool selected(WidgetTester tester, String label) => tester
      .widget<ChoiceChip>(find.widgetWithText(ChoiceChip, label))
      .selected;

  for (final brightness in Brightness.values) {
    testWidgets('shows the engine values (${brightness.name})', (tester) async {
      when(() => cubit.state).thenReturn(
        const SettingsState(
          status: SettingsStatus.ready,
          settings: AppSettings({
            'appearance.theme': 'light',
            'appearance.candles': 'classic',
            'appearance.language': 'ru',
          }),
        ),
      );
      await tester.pumpThemed(page(), brightness: brightness);
      expect(selected(tester, 'Light'), isTrue);
      expect(selected(tester, 'Dark'), isFalse);
      expect(selected(tester, 'Classic'), isTrue);
      expect(selected(tester, 'Русский'), isTrue);
    });
  }

  testWidgets('tapping a chip stores the choice', (tester) async {
    await tester.pumpThemed(page());
    await tester.tap(find.text('Light'));
    await tester.tap(find.text('Colour-blind safe'));
    await tester.tap(find.text('English'));
    verify(() => cubit.set(SettingUpdate.theme(ThemeChoice.light))).called(1);
    verify(() => cubit.set(SettingUpdate.candles(CandleColors.safe))).called(1);
    verify(() => cubit.set(SettingUpdate.language(LanguageChoice.en)))
        .called(1);
  });

  testWidgets('tapping the selected chip stores nothing', (tester) async {
    await tester.pumpThemed(page());
    await tester.tap(find.text('Dark'));
    verifyNever(() => cubit.set(any()));
  });

  testWidgets('a failed save shows a snack bar', (tester) async {
    whenListen(
      cubit,
      Stream.value(
        const SettingsState(
          status: SettingsStatus.failure,
          failure: InvalidInputFailure('no'),
        ),
      ),
      initialState: const SettingsState(status: SettingsStatus.ready),
    );
    await tester.pumpThemed(page());
    await tester.pump();
    expect(find.text('The setting could not be saved'), findsOneWidget);
  });

  testWidgets('is translated into Russian', (tester) async {
    await tester.pumpThemed(page(), locale: const Locale('ru'));
    await tester.pumpAndSettle();
    expect(find.text('Цвета свечей'), findsOneWidget);
    expect(find.text('Тёмная'), findsOneWidget);
  });

  for (final size in const [Size(390, 844), Size(844, 390), Size(1024, 1366)]) {
    testWidgets('lays out at 2x text on $size', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpThemed(page(), size: size);
      expect(tester.takeException(), isNull);
    });
  }

  test('settings map to theme mode, preset and locale', () {
    const s = AppSettings({
      'appearance.theme': 'light',
      'appearance.candles': 'safe',
      'appearance.language': 'auto',
    });
    expect(s.themeMode, ThemeMode.light);
    expect(s.candlePreset.name, 'blueOrange');
    expect(s.locale, isNull);
    expect(
      const AppSettings({'appearance.language': 'ru'}).locale,
      const Locale('ru'),
    );
  });
}
