import 'dart:math';
import 'dart:typed_data';

import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import 'package:sandchart_mobile/core/engine/bridge_failure.dart';
import 'package:sandchart_mobile/core/error/failures.dart';
import 'package:sandchart_mobile/features/chart/domain/entities/instrument.dart';
import 'package:sandchart_mobile/features/chart/domain/entities/timeframe.dart';
import 'package:sandchart_mobile/features/indicators/data/datasources/indicators_engine_data_source.dart';
import 'package:sandchart_mobile/features/indicators/data/repositories/indicator_mapper.dart';
import 'package:sandchart_mobile/features/indicators/domain/entities/chart_indicator.dart';
import 'package:sandchart_mobile/features/indicators/domain/entities/indicator.dart';
import 'package:sandchart_mobile/features/indicators/domain/repositories/indicators_repository.dart';

@LazySingleton(as: IndicatorsRepository)
class IndicatorsRepositoryImpl implements IndicatorsRepository {
  IndicatorsRepositoryImpl(this._source) : _newId = randomInstanceId;

  /// For tests: a fixed id generator.
  IndicatorsRepositoryImpl.withIds(this._source, this._newId);

  final IndicatorsDataSource _source;
  final String Function() _newId;

  @override
  Future<Either<Failure, IndicatorCatalog>> catalog() =>
      _guard(() async => IndicatorMapper.catalog(await _source.list()));

  @override
  Future<Either<Failure, IndicatorInspection>> inspect(Uint8List bytes) =>
      _guard(
        () async => IndicatorMapper.inspection(await _source.inspect(bytes)),
      );

  @override
  Future<Either<Failure, IndicatorDefinition>> install(Uint8List bytes) =>
      _guard(
        () async => IndicatorMapper.definition(await _source.install(bytes)),
      );

  @override
  Future<Either<Failure, Unit>> uninstall(String id) => _guard(() async {
    await _source.remove(id);
    return unit;
  });

  @override
  Future<Either<Failure, List<ChartIndicator>>> chartIndicators() => _guard(
    () async => (await _source.chartIndicators())
        .map(IndicatorMapper.instance)
        .toList(),
  );

  @override
  Future<Either<Failure, Unit>> saveChartIndicators(
    List<ChartIndicator> items,
  ) => _guard(() async {
    await _source.setChartIndicators(
      items.map(IndicatorMapper.instanceToDto).toList(),
    );
    return unit;
  });

  @override
  Future<Either<Failure, List<IndicatorResult>>> compute(
    InstrumentId id,
    Timeframe timeframe,
    int fromTime,
  ) => _guard(
    () async => (await _source.compute(
      id.source,
      id.symbol,
      timeframe.code,
      fromTime,
    )).map(IndicatorMapper.result).toList(),
  );

  @override
  String newInstanceId() => _newId();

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

/// `i-` plus the time and 6 random characters: unique without a round trip.
String randomInstanceId() {
  final suffix = List.generate(
    6,
    (_) => _idChars[_random.nextInt(_idChars.length)],
  ).join();
  return 'i-${DateTime.now().millisecondsSinceEpoch}-$suffix';
}
