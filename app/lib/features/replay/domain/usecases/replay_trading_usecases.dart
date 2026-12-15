import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import 'package:sandchart_mobile/core/error/failures.dart';
import 'package:sandchart_mobile/core/usecase/usecase.dart';
import 'package:sandchart_mobile/features/replay/domain/repositories/replay_repository.dart';
import 'package:sandchart_mobile/features/replay/domain/usecases/replay_params.dart';

/// Sends a trade action at the bar on screen.
@injectable
class SendReplayCommand implements UseCase<Unit, ReplayCommandParams> {
  const SendReplayCommand(this._repository);

  final ReplayRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(ReplayCommandParams p) =>
      _repository.command(p.cut, p.command);
}

/// Sets the session's balance and fee, before the first order.
@injectable
class SetReplayAccount implements UseCase<Unit, ReplayAccountParams> {
  const SetReplayAccount(this._repository);

  final ReplayRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(ReplayAccountParams p) =>
      _repository.setAccount(balance: p.balance, feePpm: p.feePpm);
}
