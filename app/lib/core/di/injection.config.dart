// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:dio/dio.dart' as _i361;
import 'package:get_it/get_it.dart' as _i174;
import 'package:injectable/injectable.dart' as _i526;
import 'package:sandchart_mobile/core/di/injection.dart' as _i67;
import 'package:sandchart_mobile/core/engine/engine_handle.dart' as _i527;
import 'package:sandchart_mobile/core/network/host_policy.dart' as _i317;
import 'package:sandchart_mobile/features/connection/data/datasources/connection_engine_data_source.dart'
    as _i807;
import 'package:sandchart_mobile/features/connection/data/repositories/connection_repository_impl.dart'
    as _i72;
import 'package:sandchart_mobile/features/connection/domain/repositories/connection_repository.dart'
    as _i211;
import 'package:sandchart_mobile/features/connection/domain/usecases/watch_connection_status.dart'
    as _i422;
import 'package:sandchart_mobile/features/connection/presentation/cubit/connection_cubit.dart'
    as _i550;
import 'package:sandchart_mobile/features/settings/data/datasources/app_info_engine_data_source.dart'
    as _i1024;
import 'package:sandchart_mobile/features/settings/data/datasources/settings_engine_data_source.dart'
    as _i11;
import 'package:sandchart_mobile/features/settings/data/repositories/app_info_repository_impl.dart'
    as _i119;
import 'package:sandchart_mobile/features/settings/data/repositories/modules_repository_impl.dart'
    as _i328;
import 'package:sandchart_mobile/features/settings/data/repositories/settings_repository_impl.dart'
    as _i239;
import 'package:sandchart_mobile/features/settings/domain/repositories/app_info_repository.dart'
    as _i1002;
import 'package:sandchart_mobile/features/settings/domain/repositories/modules_repository.dart'
    as _i714;
import 'package:sandchart_mobile/features/settings/domain/repositories/settings_repository.dart'
    as _i880;
import 'package:sandchart_mobile/features/settings/domain/usecases/get_app_info.dart'
    as _i341;
import 'package:sandchart_mobile/features/settings/domain/usecases/modules_usecases.dart'
    as _i84;
import 'package:sandchart_mobile/features/settings/domain/usecases/settings_usecases.dart'
    as _i732;
import 'package:sandchart_mobile/features/settings/presentation/cubit/about_cubit.dart'
    as _i74;
import 'package:sandchart_mobile/features/settings/presentation/cubit/modules_cubit.dart'
    as _i122;
import 'package:sandchart_mobile/features/settings/presentation/cubit/settings_cubit.dart'
    as _i77;

extension GetItInjectableX on _i174.GetIt {
  // initializes the registration of main-scope dependencies inside of GetIt
  Future<_i174.GetIt> init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) async {
    final gh = _i526.GetItHelper(this, environment, environmentFilter);
    final coreModule = _$CoreModule();
    await gh.singletonAsync<_i527.EngineHandle>(
      () => coreModule.engine(),
      preResolve: true,
    );
    gh.lazySingleton<_i1024.AppInfoDataSource>(
      () => _i1024.AppInfoEngineDataSource(),
    );
    gh.lazySingleton<_i317.HostPolicy>(
      () => coreModule.hostPolicy(gh<_i527.EngineHandle>()),
    );
    gh.lazySingleton<_i11.SettingsDataSource>(
      () => _i11.SettingsEngineDataSource(gh<_i527.EngineHandle>()),
    );
    gh.lazySingleton<_i361.Dio>(() => coreModule.dio(gh<_i317.HostPolicy>()));
    gh.lazySingleton<_i807.ConnectionDataSource>(
      () => _i807.ConnectionEngineDataSource(gh<_i527.EngineHandle>()),
    );
    gh.lazySingleton<_i1002.AppInfoRepository>(
      () => _i119.AppInfoRepositoryImpl(gh<_i1024.AppInfoDataSource>()),
    );
    gh.factory<_i341.GetAppInfo>(
      () => _i341.GetAppInfo(gh<_i1002.AppInfoRepository>()),
    );
    gh.lazySingleton<_i211.ConnectionRepository>(
      () => _i72.ConnectionRepositoryImpl(gh<_i807.ConnectionDataSource>()),
    );
    gh.lazySingleton<_i714.ModulesRepository>(
      () => _i328.ModulesRepositoryImpl(gh<_i11.SettingsDataSource>()),
    );
    gh.lazySingleton<_i880.SettingsRepository>(
      () => _i239.SettingsRepositoryImpl(gh<_i11.SettingsDataSource>()),
    );
    gh.factory<_i732.GetSettings>(
      () => _i732.GetSettings(gh<_i880.SettingsRepository>()),
    );
    gh.factory<_i732.UpdateSetting>(
      () => _i732.UpdateSetting(gh<_i880.SettingsRepository>()),
    );
    gh.factory<_i732.WatchSettings>(
      () => _i732.WatchSettings(gh<_i880.SettingsRepository>()),
    );
    gh.factory<_i422.WatchConnectionStatus>(
      () => _i422.WatchConnectionStatus(gh<_i211.ConnectionRepository>()),
    );
    gh.factory<_i84.GetModules>(
      () => _i84.GetModules(gh<_i714.ModulesRepository>()),
    );
    gh.factory<_i84.SetModuleEnabled>(
      () => _i84.SetModuleEnabled(gh<_i714.ModulesRepository>()),
    );
    gh.factory<_i84.ClearModuleData>(
      () => _i84.ClearModuleData(gh<_i714.ModulesRepository>()),
    );
    gh.lazySingleton<_i77.SettingsCubit>(
      () => _i77.SettingsCubit(
        gh<_i732.WatchSettings>(),
        gh<_i732.UpdateSetting>(),
      ),
    );
    gh.factory<_i550.ConnectionCubit>(
      () => _i550.ConnectionCubit(gh<_i422.WatchConnectionStatus>()),
    );
    gh.factory<_i74.AboutCubit>(() => _i74.AboutCubit(gh<_i341.GetAppInfo>()));
    gh.factory<_i122.ModulesCubit>(
      () => _i122.ModulesCubit(
        gh<_i84.GetModules>(),
        gh<_i84.SetModuleEnabled>(),
        gh<_i84.ClearModuleData>(),
      ),
    );
    return this;
  }
}

class _$CoreModule extends _i67.CoreModule {}
