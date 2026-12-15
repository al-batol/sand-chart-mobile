import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import 'package:sandchart_mobile/core/error/failures.dart';
import 'package:sandchart_mobile/core/usecase/usecase.dart';
import 'package:sandchart_mobile/features/connection/domain/entities/connection_status.dart';
import 'package:sandchart_mobile/features/connection/domain/repositories/connection_repository.dart';

@injectable
class WatchConnectionStatus
    implements StreamUseCase<ConnectionStatus, NoParams> {
  const WatchConnectionStatus(this._repository);

  final ConnectionRepository _repository;

  @override
  Stream<Either<Failure, ConnectionStatus>> call(NoParams params) =>
      _repository.watchStatus();
}
