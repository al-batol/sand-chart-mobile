import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sandchart_bridge/sandchart_bridge.dart';

import 'package:sandchart_mobile/core/error/failures.dart';
import 'package:sandchart_mobile/features/alerts/data/datasources/alerts_engine_data_source.dart';
import 'package:sandchart_mobile/features/alerts/data/repositories/alert_mapper.dart';
import 'package:sandchart_mobile/features/alerts/data/repositories/alerts_repository_impl.dart';
import 'package:sandchart_mobile/features/alerts/domain/entities/price_alert.dart';

import '../fixtures.dart';

class _MockSource extends Mock implements AlertsDataSource;

void main() {
  late _MockSource source;
  late StreamController<AlertEventDto> events;
  late AlertsRepositoryImpl repository;

  setUpAll(() => registerFallbackValue(AlertMapper.toDto(newAlert, id: 'x')));

  setUp(() {
    source = _MockSource();
    events = StreamController.broadcast();
    when(() => source.events()).thenAnswer((_) => events.stream);
    repository = AlertsRepositoryImpl.withIds(source, () => 'fixed-id');
  });

  tearDown(() => events.close());

  group('AlertMapper', () {
    test('maps every field of a stored alert, ticks unchanged', () {
      expect(AlertMapper.fromDto(activeDto()), activeAlert);
      final fired = AlertMapper.fromDto(
        AlertDto(
          id: 'a2',
          source: 'binance',
          symbol: 'ETHUSDT',
          priceScale: 2,
          kind: const AlertKindDto(price: 312000),
          direction: AlertDirectionDto.below,
          active: false,
          createdAt: DateTime.utc(2026, 12, 15, 9).millisecondsSinceEpoch,
          triggeredAt: DateTime.utc(2026, 12, 15, 10).millisecondsSinceEpoch,
          triggeredPrice: 311950,
        ),
      );
      expect(fired, firedAlert);
    });

    test('maps a line alert and refuses a kind with no target', () {
      expect(
        AlertMapper.targetFromDto(const AlertKindDto(drawingId: 'd1')),
        const LineTarget('d1'),
      );
      expect(
        () => AlertMapper.targetFromDto(const AlertKindDto()),
        throwsFormatException,
      );
    });

    test('a new alert keeps its scale, target and direction', () {
      final dto = AlertMapper.toDto(newAlert, id: 'n1');
      expect(dto.id, 'n1');
      expect(dto.symbol, 'BTCUSDT');
      expect(dto.source, 'binance');
      expect(dto.priceScale, 1);
      expect(dto.kind, const AlertKindDto(price: 425001));
      expect(dto.direction, AlertDirectionDto.above);
      for (final d in AlertDirection.values) {
        expect(AlertMapper.directionFromDto(AlertMapper.directionToDto(d)), d);
      }
    });
  });

  test('watchAlerts emits the list, then again on every event', () async {
    var calls = 0;
    when(() => source.list()).thenAnswer((_) async {
      calls++;
      return calls == 1 ? [] : [activeDto()];
    });
    final results = <Either<Failure, List<PriceAlert>>>[];
    final sub = repository.watchAlerts().listen(results.add);
    await pumpEventQueue();
    events.add(const AlertEventDto());
    await pumpEventQueue();
    await sub.cancel();
    expect(results.map((r) => r.getRight().toNullable()), [
      <PriceAlert>[],
      [activeAlert],
    ]);
  });

  test('a failing list becomes a Failure in the stream', () async {
    when(() => source.list()).thenThrow(
      const BridgeError(kind: BridgeErrorKind.storage, message: 'disk'),
    );
    final first = await repository.watchAlerts().first;
    expect(first.getLeft().toNullable(), const StorageFailure('disk'));
  });

  test('watchFired yields only firings', () async {
    final fired = repository.watchFired().first;
    events
      ..add(const AlertEventDto())
      ..add(AlertEventDto(fired: activeDto()));
    expect(await fired, activeAlert);
  });

  test('create sends the generated id and maps the stored alert', () async {
    when(() => source.set(any())).thenAnswer((_) async => activeDto());
    final result = await repository.create(newAlert);
    expect(result, Right<Failure, PriceAlert>(activeAlert));
    final sent =
        verify(() => source.set(captureAny())).captured.single as NewAlertDto;
    expect(sent.id, 'fixed-id');
  });

  test('engine refusals become InvalidInputFailure', () async {
    when(() => source.set(any())).thenThrow(
      const BridgeError(kind: BridgeErrorKind.invalidInput, message: 'pair'),
    );
    final result = await repository.create(newAlert);
    expect(result.getLeft().toNullable(), const InvalidInputFailure('pair'));
  });

  test('delete and rearm map results and errors', () async {
    when(() => source.delete('a1')).thenAnswer((_) async {});
    when(() => source.rearm('a1')).thenThrow(StateError('gone'));
    expect(await repository.delete('a1'), const Right<Failure, Unit>(unit));
    expect(
      (await repository.rearm('a1')).getLeft().toNullable(),
      isA<UnexpectedFailure>(),
    );
  });

  test('randomAlertId fits the engine rule', () {
    final id = randomAlertId();
    expect(RegExp(r'^[A-Za-z0-9_-]{1,64}$').hasMatch(id), isTrue);
    expect(randomAlertId(), isNot(id));
  });
}
