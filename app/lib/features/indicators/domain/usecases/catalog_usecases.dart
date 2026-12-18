import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import 'package:sandchart_mobile/core/error/failures.dart';
import 'package:sandchart_mobile/core/usecase/usecase.dart';
import 'package:sandchart_mobile/features/indicators/domain/entities/indicator.dart';
import 'package:sandchart_mobile/features/indicators/domain/repositories/indicators_repository.dart';

/// Every indicator that can be added, and what failed to load.
@injectable
class LoadIndicatorCatalog implements UseCase<IndicatorCatalog, NoParams> {
  const LoadIndicatorCatalog(this._repository);

  final IndicatorsRepository _repository;

  @override
  Future<Either<Failure, IndicatorCatalog>> call(NoParams params) =>
      _repository.catalog();
}

/// Lets the user pick a `.wasm` file and checks it, without installing.
/// Right(null) when the user cancelled.
@injectable
class PickIndicatorFile
    implements UseCase<(PickedFile, IndicatorInspection)?, NoParams> {
  const PickIndicatorFile(this._picker, this._repository);

  final IndicatorFilePicker _picker;
  final IndicatorsRepository _repository;

  @override
  Future<Either<Failure, (PickedFile, IndicatorInspection)?>> call(
    NoParams params,
  ) async {
    final picked = await _picker.pickWasm();
    switch (picked) {
      case Left(:final value):
        return Left(value);
      case Right(value: null):
        return const Right(null);
      case Right(value: final file?):
        final inspected = await _repository.inspect(file.bytes);
        return inspected.map((i) => (file, i));
    }
  }
}

/// Installs a checked file.
@injectable
class InstallIndicator implements UseCase<IndicatorDefinition, PickedFile> {
  const InstallIndicator(this._repository);

  final IndicatorsRepository _repository;

  @override
  Future<Either<Failure, IndicatorDefinition>> call(PickedFile params) =>
      _repository.install(params.bytes);
}

/// Uninstalls an installed indicator (the engine removes its chart indicators).
@injectable
class UninstallIndicator implements UseCase<Unit, String> {
  const UninstallIndicator(this._repository);

  final IndicatorsRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(String params) =>
      _repository.uninstall(params);
}
