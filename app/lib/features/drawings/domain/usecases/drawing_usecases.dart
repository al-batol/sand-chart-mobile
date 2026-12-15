import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import 'package:sandchart_mobile/core/error/failures.dart';
import 'package:sandchart_mobile/core/usecase/usecase.dart';
import 'package:sandchart_mobile/features/chart/domain/entities/instrument.dart';
import 'package:sandchart_mobile/features/chart/domain/entities/timeframe.dart';
import 'package:sandchart_mobile/features/drawings/domain/entities/drawing.dart';
import 'package:sandchart_mobile/features/drawings/domain/entities/position_result.dart';
import 'package:sandchart_mobile/features/drawings/domain/repositories/drawings_repository.dart';

@injectable
class LoadDrawings implements UseCase<List<Drawing>, InstrumentId> {
  const LoadDrawings(this._repository);

  final DrawingsRepository _repository;

  @override
  Future<Either<Failure, List<Drawing>>> call(InstrumentId id) =>
      _repository.list(id);
}

/// Stores one undo step: its deletes, then its saves, each as one write.
/// Returns the drawings as saved.
@injectable
class ApplyDrawingStep implements UseCase<List<Drawing>, DrawingStep> {
  const ApplyDrawingStep(this._repository);

  final DrawingsRepository _repository;

  @override
  Future<Either<Failure, List<Drawing>>> call(DrawingStep step) async {
    final deletes = [
      for (final e in step)
        if (e.after == null) e.id,
    ];
    final saves = [for (final e in step) ?e.after];
    if (deletes.isNotEmpty) {
      final r = await _repository.delete(deletes);
      if (r case Left(:final value)) return Left(value);
    }
    if (saves.isEmpty) return const Right([]);
    return await _repository.save(saves);
  }
}

final class PositionOutcomesParams {
  const PositionOutcomesParams(this.id, this.timeframe, this.positions);

  final InstrumentId id;
  final Timeframe timeframe;
  final List<PositionQuery> positions;
}

@injectable
class LoadPositionOutcomes
    implements UseCase<List<PositionResult>, PositionOutcomesParams> {
  const LoadPositionOutcomes(this._repository);

  final DrawingsRepository _repository;

  @override
  Future<Either<Failure, List<PositionResult>>> call(
    PositionOutcomesParams p,
  ) async {
    if (p.positions.isEmpty) return const Right([]);
    return await _repository.positionOutcomes(p.id, p.timeframe, p.positions);
  }
}
