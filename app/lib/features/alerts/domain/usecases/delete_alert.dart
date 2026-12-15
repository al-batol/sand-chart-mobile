import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import 'package:sandchart_mobile/core/error/failures.dart';
import 'package:sandchart_mobile/core/usecase/usecase.dart';
import 'package:sandchart_mobile/features/alerts/domain/repositories/alerts_repository.dart';

@injectable
class DeleteAlert implements UseCase<Unit, String> {
  const DeleteAlert(this._repository);

  final AlertsRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(String id) => _repository.delete(id);
}
