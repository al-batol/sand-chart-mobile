import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import 'package:sandchart_mobile/core/error/failures.dart';
import 'package:sandchart_mobile/core/usecase/usecase.dart';
import 'package:sandchart_mobile/features/alerts/domain/entities/alert_tap.dart';
import 'package:sandchart_mobile/features/alerts/domain/entities/price_alert.dart';
import 'package:sandchart_mobile/features/alerts/domain/repositories/alert_notifier.dart';
import 'package:sandchart_mobile/features/alerts/domain/repositories/alerts_repository.dart';
import 'package:sandchart_mobile/features/alerts/domain/usecases/create_alert.dart';
import 'package:sandchart_mobile/features/alerts/domain/usecases/delete_alert.dart';
import 'package:sandchart_mobile/features/alerts/domain/usecases/notify_fired_alert.dart';
import 'package:sandchart_mobile/features/alerts/domain/usecases/rearm_alert.dart';
import 'package:sandchart_mobile/features/alerts/domain/usecases/watch_alert_taps.dart';
import 'package:sandchart_mobile/features/alerts/domain/usecases/watch_alerts.dart';
import 'package:sandchart_mobile/features/alerts/domain/usecases/watch_fired_alerts.dart';

import '../fixtures.dart';

class _MockRepository extends Mock implements AlertsRepository;

class _MockNotifier extends Mock implements AlertNotifier;

void main() {
  late _MockRepository repository;
  late _MockNotifier notifier;

  setUpAll(() {
    registerFallbackValue(newAlert);
    registerFallbackValue(activeAlert);
  });

  setUp(() {
    repository = _MockRepository();
    notifier = _MockNotifier();
  });

  test('WatchAlerts passes the repository stream through', () async {
    when(() => repository.watchAlerts())
        .thenAnswer((_) => Stream.value(Right([activeAlert])));
    final first = await WatchAlerts(repository)(const NoParams()).first;
    expect(first.getRight().toNullable(), [activeAlert]);
  });

  test('WatchFiredAlerts wraps each firing in Right', () {
    when(() => repository.watchFired())
        .thenAnswer((_) => Stream.value(firedAlert));
    expect(
      WatchFiredAlerts(repository)(const NoParams()),
      emits(Right<Failure, PriceAlert>(firedAlert)),
    );
  });

  group('CreateAlert', () {
    test('asks for the notification permission, then creates', () async {
      when(() => notifier.requestPermission())
          .thenAnswer((_) async => const Right(true));
      when(() => repository.create(any()))
          .thenAnswer((_) async => Right(activeAlert));
      final result = await CreateAlert(repository, notifier)(newAlert);
      expect(result, Right<Failure, PriceAlert>(activeAlert));
      verifyInOrder([
        () => notifier.requestPermission(),
        () => repository.create(newAlert),
      ]);
    });

    test('creates even when the permission is refused', () async {
      when(() => notifier.requestPermission())
          .thenAnswer((_) async => const Right(false));
      when(() => repository.create(any()))
          .thenAnswer((_) async => Right(activeAlert));
      final result = await CreateAlert(repository, notifier)(newAlert);
      expect(result.isRight(), isTrue);
    });

    test('returns the repository failure', () async {
      when(() => notifier.requestPermission())
          .thenAnswer((_) async => const Left(UnexpectedFailure('no plugin')));
      when(() => repository.create(any())).thenAnswer(
        (_) async => const Left(InvalidInputFailure('unknown pair')),
      );
      final result = await CreateAlert(repository, notifier)(newAlert);
      expect(result.getLeft().toNullable(), isA<InvalidInputFailure>());
    });
  });

  test('DeleteAlert and RearmAlert call the repository with the id', () async {
    when(() => repository.delete('a1'))
        .thenAnswer((_) async => const Right(unit));
    when(() => repository.rearm('a2'))
        .thenAnswer((_) async => Right(firedAlert));
    expect(
      await DeleteAlert(repository)('a1'),
      const Right<Failure, Unit>(unit),
    );
    expect(
      await RearmAlert(repository)('a2'),
      Right<Failure, PriceAlert>(firedAlert),
    );
  });

  test('NotifyFiredAlert shows the given text', () async {
    when(
      () => notifier.show(
        any(),
        title: any(named: 'title'),
        body: any(named: 'body'),
      ),
    ).thenAnswer((_) async => const Right(unit));
    await NotifyFiredAlert(notifier)(
      NotifyFiredAlertParams(firedAlert, title: 'T', body: 'B'),
    );
    verify(() => notifier.show(firedAlert, title: 'T', body: 'B')).called(1);
  });

  test('WatchAlertTaps wraps each tap in Right', () {
    const tap = AlertTap(instrument: btc, priceScale: 2, level: 1);
    when(() => notifier.taps).thenAnswer((_) => Stream.value(tap));
    expect(
      WatchAlertTaps(notifier)(const NoParams()),
      emits(const Right<Failure, AlertTap>(tap)),
    );
  });
}
