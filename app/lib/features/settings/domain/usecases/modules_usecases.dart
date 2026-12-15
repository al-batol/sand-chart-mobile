import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import 'package:sandchart_mobile/core/error/failures.dart';
import 'package:sandchart_mobile/core/usecase/usecase.dart';
import 'package:sandchart_mobile/features/settings/domain/entities/engine_module.dart';
import 'package:sandchart_mobile/features/settings/domain/repositories/modules_repository.dart';

@injectable
class GetModules implements UseCase<List<EngineModule>, NoParams> {
  const GetModules(this._repository);
  final ModulesRepository _repository;

  @override
  Future<Either<Failure, List<EngineModule>>> call(NoParams params) =>
      _repository.modules();
}

class ModuleToggle extends Equatable {
  const ModuleToggle(this.id, {required this.enabled});
  final String id;
  final bool enabled;

  @override
  List<Object?> get props => [id, enabled];
}

@injectable
class SetModuleEnabled implements UseCase<Unit, ModuleToggle> {
  const SetModuleEnabled(this._repository);
  final ModulesRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(ModuleToggle params) =>
      _repository.setEnabled(params.id, enabled: params.enabled);
}

/// Takes the module id. The module must be off.
@injectable
class ClearModuleData implements UseCase<int, String> {
  const ClearModuleData(this._repository);
  final ModulesRepository _repository;

  @override
  Future<Either<Failure, int>> call(String params) =>
      _repository.clearData(params);
}
