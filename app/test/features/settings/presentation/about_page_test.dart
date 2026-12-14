import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import 'package:sandchart_mobile/features/settings/domain/entities/app_info.dart';
import 'package:sandchart_mobile/features/settings/presentation/cubit/about_cubit.dart';
import 'package:sandchart_mobile/features/settings/presentation/pages/about_page.dart';

import '../../../helpers/pump_app.dart';

class _MockAboutCubit extends MockCubit<AboutState> implements AboutCubit;

void main() {
  late _MockAboutCubit cubit;

  setUp(() => cubit = _MockAboutCubit());

  Widget view() =>
      BlocProvider<AboutCubit>.value(value: cubit, child: const AboutView());

  for (final brightness in Brightness.values) {
    testWidgets('shows versions when ready (${brightness.name})', (
      tester,
    ) async {
      when(() => cubit.state).thenReturn(
        const AboutState.ready(
          AppInfo(bridgeVersion: '0.1.0', coreRevision: '8ca6aa51a7bc17ad'),
        ),
      );
      await tester.pumpThemed(view(), brightness: brightness);
      expect(find.text('0.1.0'), findsOneWidget);
      expect(find.text('8ca6aa5'), findsOneWidget);
    });
  }

  testWidgets('shows a retry button on failure', (tester) async {
    when(() => cubit.state).thenReturn(const AboutState.failure('boom'));
    await tester.pumpThemed(view());
    expect(find.text('Try again'), findsOneWidget);
  });

  testWidgets('lays out on a tablet and at 2x text size', (tester) async {
    when(() => cubit.state).thenReturn(
      const AboutState.ready(
        AppInfo(bridgeVersion: '0.1.0', coreRevision: 'abc'),
      ),
    );
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpThemed(view(), size: const Size(1024, 1366));
    expect(tester.takeException(), isNull);
  });
}
