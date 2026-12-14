import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import 'package:sandchart_mobile/core/error/failures.dart';
import 'package:sandchart_mobile/features/settings/data/datasources/app_info_engine_data_source.dart';
import 'package:sandchart_mobile/features/settings/domain/entities/app_info.dart';
import 'package:sandchart_mobile/features/settings/domain/repositories/app_info_repository.dart';

@LazySingleton(as: AppInfoRepository)
class AppInfoRepositoryImpl implements AppInfoRepository {
  const AppInfoRepositoryImpl(this._source);

  final AppInfoDataSource _source;

  @override
  Future<Either<Failure, AppInfo>> getAppInfo() async {
    try {
      return Right(
        AppInfo(
          bridgeVersion: _source.bridgeVersion(),
          coreRevision: _source.coreRevision(),
        ),
      );
    } on Object catch (e) {
      return Left(UnexpectedFailure(e.toString()));
    }
  }
}
