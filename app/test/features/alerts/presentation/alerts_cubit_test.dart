import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import 'package:sandchart_mobile/core/error/failures.dart';
import 'package:sandchart_mobile/core/usecase/usecase.dart';
import 'package:sandchart_mobile/features/alerts/domain/entities/alert_tap.dart';
import 'package:sandchart_mobile/features/alerts/domain/entities/price_alert.dart';
import 'package:sandchart_mobile/features/alerts/domain/usecases/create_alert.dart';
import 'package:sandchart_mobile/features/alerts/domain/usecases/delete_alert.dart';
import 'package:sandchart_mobile/features/alerts/domain/usecases/notify_fired_alert.dart';
import 'package:sandchart_mobile/features/alerts/domain/usecases/rearm_alert.dart';
import 'package:sandchart_mobile/features/alerts/domain/usecases/watch_alert_taps.dart';
import 'package:sandchart_mobile/features/alerts/domain/usecases/watch_alerts.dart';
import 'package:sandchart_mobile/features/alerts/domain/usecases/watch_fired_alerts.dart';
import 'package:sandchart_mobile/features/alerts/presentation/cubit/alerts_cubit.dart';

import '../fixtures.dart';

class _WatchAlerts extends Mock implements WatchAlerts;

class _WatchFired extends Mock implements WatchFiredAlerts;

class _WatchTaps extends Mock implements WatchAlertTaps;

class _Create extends Mock implements CreateAlert;

class _Delete extends Mock implements DeleteAlert;

class _Rearm extends Mock implements RearmAlert;

class _Notify extends Mock implements NotifyFiredAlert;

void main() {
  late _WatchAlerts watchAlerts;
  late _WatchFired watchFired;
  late _WatchTaps watchTaps;
  late _Create create;
  late _Delete delete;
  late _Rearm rearm;
  late _Notify notify;
  late StreamController<Either<Failure, List<PriceAlert>>> lists;
  late StreamController<Either<Failure, PriceAlert>> fired;
  late StreamController<Either<Failure, AlertTap>> taps;

  setUpAll(() {
    registerFallbackValue(const NoParams());
    registerFallbackValue(newAlert);
    registerFallbackValue(
      NotifyFiredAlertParams(activeAlert, title: '', body: ''),
    );
  });

  setUp(() {
    watchAlerts = _WatchAlerts();
    watchFired = _WatchFired();
    watchTaps = _WatchTaps();
    create = _Create();
    delete = _Delete();
    rearm = _Rearm();
    notify = _Notify();
    lists = StreamController();
    fired = StreamController();
    taps = StreamController();
    when(() => watchAlerts(any())).thenAnswer((_) => lists.stream);
    when(() => watchFired(any())).thenAnswer((_) => fired.stream);
    when(() => watchTaps(any())).thenAnswer((_) => taps.stream);
  });

  AlertsCubit build() => AlertsCubit(
    watchAlerts,
    watchFired,
    watchTaps,
    create,
    delete,
    rearm,
    notify,
  );

  blocTest<AlertsCubit, AlertsState>(
    'loads, then shows each new list',
    build: build,
    act: (cubit) async {
      cubit.start();
      lists.add(const Right([]));
      await pumpEventQueue();
      lists.add(Right([activeAlert, firedAlert]));
    },
    expect: () => [
      const AlertsState(status: AlertsStatus.loading),
      const AlertsState(status: AlertsStatus.ready),
      AlertsState(
        status: AlertsStatus.ready,
        alerts: [activeAlert, firedAlert],
      ),
    ],
    verify: (cubit) {
      expect(cubit.state.active, [activeAlert]);
      expect(cubit.state.triggered, [firedAlert]);
    },
  );

  blocTest<AlertsCubit, AlertsState>(
    'a failure keeps the last list',
    build: build,
    seed: () => AlertsState(status: AlertsStatus.ready, alerts: [activeAlert]),
    act: (cubit) {
      cubit.start();
      lists.add(const Left(StorageFailure('disk')));
    },
    skip: 1,
    expect: () => [
      AlertsState(
        status: AlertsStatus.failure,
        alerts: [activeAlert],
        error: 'disk',
      ),
    ],
  );

  blocTest<AlertsCubit, AlertsState>(
    'reports firings and taps until handled',
    build: build,
    act: (cubit) async {
      cubit.start();
      fired.add(Right(firedAlert));
      await pumpEventQueue();
      cubit.firedHandled();
      taps.add(const Right(AlertTap(instrument: btc, priceScale: 2, level: 5)));
      await pumpEventQueue();
      cubit.tapHandled();
    },
    skip: 1,
    expect: () => [
      AlertsState(status: AlertsStatus.loading, fired: firedAlert),
      const AlertsState(status: AlertsStatus.loading),
      const AlertsState(
        status: AlertsStatus.loading,
        tap: AlertTap(instrument: btc, priceScale: 2, level: 5),
      ),
      const AlertsState(status: AlertsStatus.loading),
    ],
  );

  test('start twice subscribes once', () async {
    build()
      ..start()
      ..start();
    verify(() => watchAlerts(any())).called(1);
  });

  test('actions return the failure or null', () async {
    when(() => create(any())).thenAnswer((_) async => Right(activeAlert));
    when(() => delete(any()))
        .thenAnswer((_) async => const Left(StorageFailure('x')));
    when(() => rearm(any())).thenAnswer((_) async => Right(activeAlert));
    when(() => notify(any())).thenAnswer((_) async => const Right(unit));
    final cubit = build();
    expect(await cubit.create(newAlert), isNull);
    expect(await cubit.delete('a1'), const StorageFailure('x'));
    expect(await cubit.rearm('a2'), isNull);
    await cubit.notify(firedAlert, title: 'T', body: 'B');
    final params =
        verify(() => notify(captureAny())).captured.single
            as NotifyFiredAlertParams;
    expect((params.alert, params.title, params.body), (firedAlert, 'T', 'B'));
  });
}
