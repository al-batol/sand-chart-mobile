import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import 'package:sandchart_mobile/core/error/failures.dart';
import 'package:sandchart_mobile/core/usecase/usecase.dart';
import 'package:sandchart_mobile/features/chart/domain/entities/candle_page.dart';
import 'package:sandchart_mobile/features/replay/domain/entities/replay_snapshot.dart';
import 'package:sandchart_mobile/features/replay/domain/repositories/replay_repository.dart';
import 'package:sandchart_mobile/features/replay/domain/usecases/replay_params.dart';

/// Bars of the pair to pick the replay's start from.
@injectable
class LoadStartCandles implements UseCase<CandlePage, StartCandlesParams> {
  const LoadStartCandles(this._repository);

  final ReplayRepository _repository;

  @override
  Future<Either<Failure, CandlePage>> call(StartCandlesParams p) =>
      _repository.loadStartCandles(p.id, p.timeframe, before: p.before);
}

/// Starts a replay (replacing any open one) and returns every revealed bar.
@injectable
class StartReplay implements UseCase<ReplaySnapshot, StartReplayParams> {
  const StartReplay(this._repository);

  final ReplayRepository _repository;

  @override
  Future<Either<Failure, ReplaySnapshot>> call(StartReplayParams p) => p.exact
      ? _repository.start(p.id, p.base, p.time)
      : _repository.startNear(p.id, p.base, p.time);
}

/// Reveals up to n base bars; returns the new cut.
@injectable
class StepReplay implements UseCase<int, int> {
  const StepReplay(this._repository);

  final ReplayRepository _repository;

  @override
  Future<Either<Failure, int>> call(int bars) => bars < 1
      ? Future.syncValue(
          Left(InvalidInputFailure('a step reveals 1 bar or more, not $bars')),
        )
      : _repository.step(bars);
}

/// Reveals bars until the open trade exits, at most n.
@injectable
class StepReplayUntilExit implements UseCase<ReplayStepResult, int> {
  const StepReplayUntilExit(this._repository);

  final ReplayRepository _repository;

  /// The engine's most bars per call.
  static const int maxBars = 5000;

  @override
  Future<Either<Failure, ReplayStepResult>> call(int bars) =>
      _repository.stepUntilExit(bars.clamp(1, maxBars));
}

/// What a chart of a timeframe shows of the session now.
@injectable
class LoadReplayState implements UseCase<ReplaySnapshot, ReplayStateParams> {
  const LoadReplayState(this._repository);

  final ReplayRepository _repository;

  @override
  Future<Either<Failure, ReplaySnapshot>> call(ReplayStateParams p) =>
      _repository.state(
        p.timeframe,
        cursor: p.cursor,
        tradesFrom: p.tradesFrom,
      );
}

/// Closes the session.
@injectable
class ExitReplay implements UseCase<Unit, NoParams> {
  const ExitReplay(this._repository);

  final ReplayRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(NoParams _) => _repository.exit();
}
