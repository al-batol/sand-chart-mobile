import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import 'package:sandchart_mobile/core/error/failures.dart';
import 'package:sandchart_mobile/core/usecase/usecase.dart';
import 'package:sandchart_mobile/features/replay/domain/entities/replay_snapshot.dart';
import 'package:sandchart_mobile/features/replay/domain/repositories/replay_repository.dart';

/// The session as a desktop-compatible `.replay` file.
@injectable
class ExportReplay implements UseCase<ReplayFileData, NoParams> {
  const ExportReplay(this._repository);

  final ReplayRepository _repository;

  @override
  Future<Either<Failure, ReplayFileData>> call(NoParams _) =>
      _repository.export();
}

/// Opens a `.replay` file as the session.
@injectable
class OpenReplayFile implements UseCase<ReplaySnapshot, List<int>> {
  const OpenReplayFile(this._repository);

  final ReplayRepository _repository;

  /// The engine refuses bigger files; checked before the bytes cross.
  static const int maxBytes = 32 * 1024 * 1024;

  @override
  Future<Either<Failure, ReplaySnapshot>> call(List<int> bytes) =>
      bytes.length > maxBytes
      ? Future.syncValue(
          Left(
            InvalidInputFailure(
              'the replay file is ${bytes.length} bytes, above $maxBytes',
            ),
          ),
        )
      : _repository.open(bytes);
}
