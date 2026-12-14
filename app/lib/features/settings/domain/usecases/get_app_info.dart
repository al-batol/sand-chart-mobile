import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import 'package:sandchart_mobile/core/error/failures.dart';
import 'package:sandchart_mobile/core/usecase/usecase.dart';
import 'package:sandchart_mobile/features/settings/domain/entities/app_info.dart';
import 'package:sandchart_mobile/features/settings/domain/repositories/app_info_repository.dart';

@injectable
class GetAppInfo implements UseCase<AppInfo, NoParams> {
  const GetAppInfo(this._repository);

  final AppInfoRepository _repository;

  @override
  Future<Either<Failure, AppInfo>> call(NoParams params) =>
      _repository.getAppInfo();
}
