import 'package:fpdart/fpdart.dart';

import 'package:sandchart_mobile/core/error/failures.dart';
import 'package:sandchart_mobile/features/chart/domain/entities/instrument.dart';
import 'package:sandchart_mobile/features/chart/domain/entities/timeframe.dart';
import 'package:sandchart_mobile/features/drawings/domain/entities/drawing.dart';
import 'package:sandchart_mobile/features/drawings/domain/entities/position_result.dart';

abstract interface class DrawingsRepository {
  /// The pair's drawings in paint order, at its current tick size.
  Future<Either<Failure, List<Drawing>>> list(InstrumentId id);

  /// Stores drawings in one write, all or none; returns them as saved.
  Future<Either<Failure, List<Drawing>>> save(List<Drawing> drawings);

  /// Removes drawings (and the alerts on them) in one write.
  Future<Either<Failure, Unit>> delete(List<String> ids);

  Future<Either<Failure, List<PositionResult>>> positionOutcomes(
    InstrumentId id,
    Timeframe timeframe,
    List<PositionQuery> positions,
  );
}
