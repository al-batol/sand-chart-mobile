import 'package:fpdart/fpdart.dart';

import 'package:sandchart_mobile/core/error/failures.dart';
import 'package:sandchart_mobile/features/settings/domain/entities/app_info.dart';

abstract interface class AppInfoRepository {
  Future<Either<Failure, AppInfo>> getAppInfo();
}
