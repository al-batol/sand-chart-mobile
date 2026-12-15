import 'dart:async';
import 'dart:math';

import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';
import 'package:sandchart_bridge/sandchart_bridge.dart';

import 'package:sandchart_mobile/core/engine/bridge_failure.dart';
import 'package:sandchart_mobile/core/error/failures.dart';
import 'package:sandchart_mobile/features/alerts/data/datasources/alerts_engine_data_source.dart';
import 'package:sandchart_mobile/features/alerts/data/repositories/alert_mapper.dart';
import 'package:sandchart_mobile/features/alerts/domain/entities/price_alert.dart';
import 'package:sandchart_mobile/features/alerts/domain/repositories/alerts_repository.dart';

/// Makes the 1 to 64 character `[A-Za-z0-9_-]` id the engine wants.
typedef AlertIdGenerator = String Function();

@LazySingleton(as: AlertsRepository)
class AlertsRepositoryImpl implements AlertsRepository {
  AlertsRepositoryImpl(this._source) : _newId = randomAlertId;

  /// For tests: a fixed id generator.
  AlertsRepositoryImpl.withIds(this._source, this._newId);

  final AlertsDataSource _source;
  final AlertIdGenerator _newId;

  @override
  Stream<Either<Failure, List<PriceAlert>>> watchAlerts() {
    late StreamController<Either<Failure, List<PriceAlert>>> controller;
    StreamSubscription<AlertEventDto>? sub;
    var reading = Future<void>.value();

    // Reads are chained so lists arrive in the order the changes happened.
    void read() => reading = reading.then((_) async {
      final result = await _guard(
        () async => (await _source.list()).map(AlertMapper.fromDto).toList(),
      );
      if (!controller.isClosed) controller.add(result);
    });

    controller = StreamController(
      onListen: () {
        // Subscribe first, so a change during the first read is not missed.
        sub = _source.events().listen(
          (_) => read(), // a firing changes the list too
          onError: (Object e) {
            if (!controller.isClosed) controller.add(Left(failureFromError(e)));
          },
        );
        read();
      },
      onCancel: () => sub?.cancel(),
    );
    return controller.stream;
  }

  @override
  Stream<PriceAlert> watchFired() => _source
      .events()
      .handleError((Object _) {}) // watchAlerts reports stream errors
      .map((e) => e.fired)
      .where((a) => a != null)
      .map((a) => AlertMapper.fromDto(a!));

  @override
  Future<Either<Failure, PriceAlert>> create(NewAlert alert) => _guard(
    () async => AlertMapper.fromDto(
      await _source.set(AlertMapper.toDto(alert, id: _newId())),
    ),
  );

  @override
  Future<Either<Failure, PriceAlert>> rearm(String id) =>
      _guard(() async => AlertMapper.fromDto(await _source.rearm(id)));

  @override
  Future<Either<Failure, Unit>> delete(String id) => _guard(() async {
    await _source.delete(id);
    return unit;
  });

  static Future<Either<Failure, T>> _guard<T>(Future<T> Function() f) async {
    try {
      return Right(await f());
    } on Object catch (e) {
      return Left(failureFromError(e));
    }
  }
}

final Random _random = Random.secure();
const String _idChars =
    'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';

/// `m-` plus the time and 8 random characters: unique without a round trip,
/// and sorts by creation.
String randomAlertId() {
  final suffix = List.generate(
    8,
    (_) => _idChars[_random.nextInt(_idChars.length)],
  ).join();
  return 'm-${DateTime.now().millisecondsSinceEpoch}-$suffix';
}
