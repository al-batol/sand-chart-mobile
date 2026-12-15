import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import 'package:sandchart_mobile/core/error/failures.dart';
import 'package:sandchart_mobile/core/usecase/usecase.dart';
import 'package:sandchart_mobile/features/settings/domain/entities/app_settings.dart';
import 'package:sandchart_mobile/features/settings/domain/repositories/settings_repository.dart';

@injectable
class GetSettings implements UseCase<AppSettings, NoParams> {
  const GetSettings(this._repository);
  final SettingsRepository _repository;

  @override
  Future<Either<Failure, AppSettings>> call(NoParams params) =>
      _repository.load();
}

@injectable
class UpdateSetting implements UseCase<Unit, SettingUpdate> {
  const UpdateSetting(this._repository);
  final SettingsRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(SettingUpdate params) =>
      _repository.update(params);
}

@injectable
class WatchSettings implements StreamUseCase<AppSettings, NoParams> {
  const WatchSettings(this._repository);
  final SettingsRepository _repository;

  @override
  Stream<Either<Failure, AppSettings>> call(NoParams params) =>
      _repository.watch();
}
