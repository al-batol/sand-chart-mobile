import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import 'package:sandchart_mobile/features/alerts/domain/entities/alert_tap.dart';
import 'package:sandchart_mobile/features/alerts/presentation/cubit/alerts_cubit.dart';
import 'package:sandchart_mobile/features/alerts/presentation/widgets/alerts_listener.dart';

import '../../../helpers/pump_app.dart';
import '../fixtures.dart';

class _MockCubit extends MockCubit<AlertsState> implements AlertsCubit;

void main() {
  late _MockCubit cubit;
  late List<String> opened;

  setUpAll(() => registerFallbackValue(activeAlert));

  setUp(() {
    cubit = _MockCubit();
    opened = [];
    when(
      () => cubit.notify(
        any(),
        title: any(named: 'title'),
        body: any(named: 'body'),
      ),
    ).thenAnswer((_) async {});
  });

  Future<void> pump(WidgetTester tester, List<AlertsState> states) async {
    whenListen(
      cubit,
      Stream.fromIterable(states),
      initialState: const AlertsState(),
    );
    await tester.pumpThemed(
      BlocProvider<AlertsCubit>.value(
        value: cubit,
        child: AlertsListener(onOpenChart: opened.add, child: const SizedBox()),
      ),
    );
    await tester.pump();
  }

  testWidgets('a firing shows a localised notification once', (tester) async {
    await pump(tester, [AlertsState(fired: firedAlert)]);
    verify(
      () => cubit.notify(
        firedAlert,
        title: 'ETHUSDT fell to 3119.50',
        body: 'Tap to open the chart.',
      ),
    ).called(1);
    verify(() => cubit.firedHandled()).called(1);
  });

  testWidgets('a tap opens the chart at the level', (tester) async {
    await pump(tester, [
      const AlertsState(
        tap: AlertTap(instrument: btc, priceScale: 2, level: 4250012),
      ),
    ]);
    expect(opened, ['/chart/BTCUSDT/1h?source=binance&level=42500.12']);
    verify(() => cubit.tapHandled()).called(1);
  });
}
