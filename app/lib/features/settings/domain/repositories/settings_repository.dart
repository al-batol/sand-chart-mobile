import 'package:fpdart/fpdart.dart';

import 'package:sandchart_mobile/core/error/failures.dart';
import 'package:sandchart_mobile/features/settings/domain/entities/app_settings.dart';

abstract interface class SettingsRepository {
  Future<Either<Failure, AppSettings>> load();

  Future<Either<Failure, Unit>> update(SettingUpdate update);

  /// The current settings, then the whole settings again after every change.
  Stream<Either<Failure, AppSettings>> watch();
}
