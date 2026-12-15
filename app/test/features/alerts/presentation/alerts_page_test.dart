import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import 'package:sandchart_mobile/core/error/failures.dart';
import 'package:sandchart_mobile/core/widgets/status_views.dart';
import 'package:sandchart_mobile/features/alerts/domain/entities/price_alert.dart';
import 'package:sandchart_mobile/features/alerts/presentation/cubit/alerts_cubit.dart';
import 'package:sandchart_mobile/features/alerts/presentation/pages/alerts_page.dart';
import 'package:sandchart_mobile/features/alerts/presentation/widgets/create_alert_sheet.dart';
import 'package:sandchart_mobile/features/chart/domain/entities/instrument.dart';

import '../../../helpers/pump_app.dart';
import '../fixtures.dart';

class _MockCubit extends MockCubit<AlertsState> implements AlertsCubit;

void main() {
  late _MockCubit cubit;

  setUpAll(() => registerFallbackValue(newAlert));

  setUp(() {
    cubit = _MockCubit();
    when(() => cubit.state).thenReturn(
      AlertsState(
        status: AlertsStatus.ready,
        alerts: [activeAlert, firedAlert],
      ),
    );
  });

  Future<void> pump(
    WidgetTester tester, {
    Brightness brightness = Brightness.dark,
    Size size = const Size(390, 844),
  }) => tester.pumpThemed(
    BlocProvider<AlertsCubit>.value(value: cubit, child: const AlertsPage()),
    brightness: brightness,
    size: size,
  );

  const sizes = {
    'phone portrait': Size(390, 844),
    'phone landscape': Size(844, 390),
    'tablet': Size(1024, 1366),
  };

  for (final brightness in Brightness.values) {
    for (final MapEntry(key: name, value: size) in sizes.entries) {
      testWidgets('lists active and triggered alerts ($name, $brightness)', (
        tester,
      ) async {
        await pump(tester, brightness: brightness, size: size);
        expect(find.text('Active'), findsOneWidget);
        expect(find.text('Triggered'), findsOneWidget);
        expect(
          find.textContaining('BTCUSDT  42500.12', findRichText: true),
          findsOneWidget,
        );
        expect(find.textContaining('Fired at 3119.50'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('lays out at text scale 2.0', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await pump(tester);
    expect(tester.takeException(), isNull);
  });

  final states = {
    'empty': (const AlertsState(status: AlertsStatus.ready), 'No alerts yet'),
    'loading': (const AlertsState(status: AlertsStatus.loading), null),
    'failure': (
      const AlertsState(status: AlertsStatus.failure, error: 'x'),
      'Something went wrong',
    ),
  };
  for (final MapEntry(key: name, value: (state, text)) in states.entries) {
    testWidgets('$name state', (tester) async {
      when(() => cubit.state).thenReturn(state);
      await pump(tester);
      if (text == null) {
        expect(find.byType(LoadingView), findsOneWidget);
      } else {
        expect(find.text(text), findsOneWidget);
      }
    });
  }

  testWidgets('delete from the menu calls the cubit', (tester) async {
    when(() => cubit.delete(any())).thenAnswer((_) async => null);
    await pump(tester);
    await tester.tap(find.byTooltip('Alert actions').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    verify(() => cubit.delete('a1')).called(1);
    expect(find.text('Alert deleted'), findsOneWidget);
  });

  testWidgets('re-arm is offered only for fired alerts', (tester) async {
    when(() => cubit.rearm(any()))
        .thenAnswer((_) async => const InvalidInputFailure('no'));
    await pump(tester);
    await tester.tap(find.byTooltip('Alert actions').first);
    await tester.pumpAndSettle();
    expect(find.text('Re-arm'), findsNothing);
    await tester.tapAt(Offset.zero);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Alert actions').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Re-arm'));
    await tester.pumpAndSettle();
    verify(() => cubit.rearm('a2')).called(1);
    expect(find.textContaining('refused'), findsOneWidget);
  });

  testWidgets('the create sheet validates and submits exact ticks', (
    tester,
  ) async {
    when(() => cubit.create(any())).thenAnswer((_) async => null);
    await pump(tester);
    await tester.tap(find.text('New alert'));
    await tester.pumpAndSettle();
    expect(find.byType(CreateAlertSheet), findsOneWidget);

    await tester.tap(find.text('Create'));
    await tester.pumpAndSettle();
    expect(find.text('Enter a pair such as BTCUSDT'), findsOneWidget);
    expect(find.textContaining('Enter a price above zero'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).first, 'ethusdt');
    await tester.enterText(find.byType(TextFormField).last, '3100.25');
    await tester.tap(find.text('Below'));
    await tester.tap(find.text('Create'));
    await tester.pumpAndSettle();
    verify(
      () => cubit.create(
        const NewAlert(
          instrument: InstrumentId.binance('ETHUSDT'),
          priceScale: 2,
          target: PriceTarget(310025),
          direction: AlertDirection.below,
        ),
      ),
    ).called(1);
    expect(find.byType(CreateAlertSheet), findsNothing);
  });

  testWidgets('a refused alert keeps the sheet open with the reason', (
    tester,
  ) async {
    when(() => cubit.create(any()))
        .thenAnswer((_) async => const ModuleOffFailure('off'));
    await pump(tester, brightness: Brightness.light);
    await tester.tap(find.text('New alert'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, 'BTCUSDT');
    await tester.enterText(find.byType(TextFormField).last, '1');
    await tester.tap(find.text('Create'));
    await tester.pumpAndSettle();
    expect(find.byType(CreateAlertSheet), findsOneWidget);
    expect(find.textContaining('turned off in Settings'), findsOneWidget);
  });
}
