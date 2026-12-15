import 'package:fpdart/fpdart.dart';

import 'package:sandchart_mobile/core/error/failures.dart';
import 'package:sandchart_mobile/features/settings/domain/entities/engine_module.dart';

abstract interface class ModulesRepository {
  Future<Either<Failure, List<EngineModule>>> modules();

  Future<Either<Failure, Unit>> setEnabled(String id, {required bool enabled});

  /// Deletes the module's cached candles; returns how many went.
  Future<Either<Failure, int>> clearData(String id);
}
