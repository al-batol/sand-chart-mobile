import 'package:fpdart/fpdart.dart';

import 'package:sandchart_mobile/core/di/injection.dart';
import 'package:sandchart_mobile/core/error/failures.dart';
import 'package:sandchart_mobile/features/chart/domain/entities/instrument.dart';
import 'package:sandchart_mobile/features/chart/domain/entities/timeframe.dart';
import 'package:sandchart_mobile/features/drawings/domain/entities/drawing.dart';
import 'package:sandchart_mobile/features/drawings/domain/entities/position_result.dart';
import 'package:sandchart_mobile/features/drawings/domain/repositories/drawings_repository.dart';
import 'package:sandchart_mobile/features/drawings/domain/usecases/drawing_usecases.dart';
import 'package:sandchart_mobile/features/drawings/presentation/bloc/drawings_bloc.dart';

/// Drawings kept in memory, as the engine would store them.
class FakeDrawingsRepository implements DrawingsRepository {
  final Map<String, Drawing> store = {};

  /// The next save fails with this.
  Failure? failNextSave;

  /// Outcomes returned for every position, by drawing id.
  Map<String, PositionResult> outcomes = {};

  @override
  Future<Either<Failure, List<Drawing>>> list(InstrumentId id) async {
    final list = store.values.where((d) => d.instrument == id).toList()
      ..sort((a, b) => a.z.compareTo(b.z));
    return Right(list);
  }

  @override
  Future<Either<Failure, List<Drawing>>> save(List<Drawing> drawings) async {
    final f = failNextSave;
    if (f != null) {
      failNextSave = null;
      return Left(f);
    }
    for (final d in drawings) {
      store[d.id] = d;
    }
    return Right(drawings);
  }

  @override
  Future<Either<Failure, Unit>> delete(List<String> ids) async {
    ids.forEach(store.remove);
    return const Right(unit);
  }

  @override
  Future<Either<Failure, List<PositionResult>>> positionOutcomes(
    InstrumentId id,
    Timeframe timeframe,
    List<PositionQuery> positions,
  ) async => Right([for (final p in positions) ?outcomes[p.drawingId]]);
}

/// Registers a [DrawingsBloc] over [repo] in get_it, once.
FakeDrawingsRepository registerFakeDrawingsBloc([
  FakeDrawingsRepository? repo,
]) {
  final r = repo ?? FakeDrawingsRepository();
  if (!getIt.isRegistered<DrawingsBloc>()) {
    getIt.registerFactory<DrawingsBloc>(
      () => DrawingsBloc(
        LoadDrawings(r),
        ApplyDrawingStep(r),
        LoadPositionOutcomes(r),
      ),
    );
  }
  return r;
}
