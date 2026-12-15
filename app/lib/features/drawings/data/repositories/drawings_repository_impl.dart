import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import 'package:sandchart_mobile/core/engine/bridge_failure.dart';
import 'package:sandchart_mobile/core/error/failures.dart';
import 'package:sandchart_mobile/features/chart/domain/entities/instrument.dart';
import 'package:sandchart_mobile/features/chart/domain/entities/timeframe.dart';
import 'package:sandchart_mobile/features/drawings/data/datasources/drawings_engine_data_source.dart';
import 'package:sandchart_mobile/features/drawings/data/repositories/drawing_mapper.dart';
import 'package:sandchart_mobile/features/drawings/domain/entities/drawing.dart';
import 'package:sandchart_mobile/features/drawings/domain/entities/position_result.dart';
import 'package:sandchart_mobile/features/drawings/domain/repositories/drawings_repository.dart';

@LazySingleton(as: DrawingsRepository)
class DrawingsRepositoryImpl implements DrawingsRepository {
  DrawingsRepositoryImpl(this._source);

  final DrawingsDataSource _source;

  @override
  Future<Either<Failure, List<Drawing>>> list(InstrumentId id) => _guard(
    () async => (await _source.list(
      id.source,
      id.symbol,
    )).map(DrawingMapper.fromDto).toList(),
  );

  @override
  Future<Either<Failure, List<Drawing>>> save(List<Drawing> drawings) => _guard(
    () async =>
        (await _source.save(drawings.map(DrawingMapper.toDto).toList()))
            .map(DrawingMapper.fromDto)
            .toList(),
  );

  @override
  Future<Either<Failure, Unit>> delete(List<String> ids) => _guard(() async {
    await _source.delete(ids);
    return unit;
  });

  @override
  Future<Either<Failure, List<PositionResult>>> positionOutcomes(
    InstrumentId id,
    Timeframe timeframe,
    List<PositionQuery> positions,
  ) => _guard(
    () async => (await _source.outcomes(
      id.source,
      id.symbol,
      timeframe.code,
      positions.map(DrawingMapper.positionToDto).toList(),
    )).map(DrawingMapper.outcomeFromDto).toList(),
  );

  static Future<Either<Failure, T>> _guard<T>(Future<T> Function() f) async {
    try {
      return Right(await f());
    } on Object catch (e) {
      return Left(failureFromError(e));
    }
  }
}
