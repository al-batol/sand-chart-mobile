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
import 'package:sandchart_mobile/features/alerts/data/datasources/alerts_engine_data_source.dart'
    as _i421;
import 'package:sandchart_mobile/features/alerts/data/notifications/local_alert_notifier.dart'
    as _i492;
import 'package:sandchart_mobile/features/alerts/data/repositories/alerts_repository_impl.dart'
    as _i811;
import 'package:sandchart_mobile/features/alerts/domain/repositories/alert_notifier.dart'
    as _i68;
import 'package:sandchart_mobile/features/alerts/domain/repositories/alerts_repository.dart'
    as _i94;
import 'package:sandchart_mobile/features/alerts/domain/usecases/create_alert.dart'
    as _i925;
import 'package:sandchart_mobile/features/alerts/domain/usecases/delete_alert.dart'
    as _i241;
import 'package:sandchart_mobile/features/alerts/domain/usecases/notify_fired_alert.dart'
    as _i24;
import 'package:sandchart_mobile/features/alerts/domain/usecases/rearm_alert.dart'
    as _i633;
import 'package:sandchart_mobile/features/alerts/domain/usecases/watch_alert_taps.dart'
    as _i166;
import 'package:sandchart_mobile/features/alerts/domain/usecases/watch_alerts.dart'
    as _i575;
import 'package:sandchart_mobile/features/alerts/domain/usecases/watch_fired_alerts.dart'
    as _i407;
import 'package:sandchart_mobile/features/alerts/presentation/cubit/alerts_cubit.dart'
    as _i882;
import 'package:sandchart_mobile/features/chart/data/datasources/chart_engine_data_source.dart'
    as _i776;
import 'package:sandchart_mobile/features/chart/data/repositories/chart_repository_impl.dart'
    as _i779;
import 'package:sandchart_mobile/features/chart/domain/repositories/chart_repository.dart'
    as _i318;
import 'package:sandchart_mobile/features/chart/domain/usecases/last_chart_usecases.dart'
    as _i280;
import 'package:sandchart_mobile/features/chart/domain/usecases/load_candles.dart'
    as _i1058;
import 'package:sandchart_mobile/features/chart/domain/usecases/load_older_candles.dart'
    as _i1022;
import 'package:sandchart_mobile/features/chart/domain/usecases/watch_live_candles.dart'
    as _i493;
import 'package:sandchart_mobile/features/chart/presentation/bloc/chart_bloc.dart'
    as _i269;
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
import 'package:sandchart_mobile/features/drawings/data/datasources/drawings_engine_data_source.dart'
    as _i656;
import 'package:sandchart_mobile/features/drawings/data/repositories/drawings_repository_impl.dart'
    as _i504;
import 'package:sandchart_mobile/features/drawings/domain/repositories/drawings_repository.dart'
    as _i989;
import 'package:sandchart_mobile/features/drawings/domain/usecases/drawing_usecases.dart'
    as _i337;
import 'package:sandchart_mobile/features/drawings/presentation/bloc/drawings_bloc.dart'
    as _i1023;
import 'package:sandchart_mobile/features/indicators/data/datasources/file_selector_picker.dart'
    as _i219;
import 'package:sandchart_mobile/features/indicators/data/datasources/indicators_engine_data_source.dart'
    as _i563;
import 'package:sandchart_mobile/features/indicators/data/repositories/indicators_repository_impl.dart'
    as _i777;
import 'package:sandchart_mobile/features/indicators/domain/repositories/indicators_repository.dart'
    as _i448;
import 'package:sandchart_mobile/features/indicators/domain/usecases/catalog_usecases.dart'
    as _i1046;
import 'package:sandchart_mobile/features/indicators/domain/usecases/chart_indicator_usecases.dart'
    as _i639;
import 'package:sandchart_mobile/features/indicators/presentation/cubit/indicators_cubit.dart'
    as _i95;
import 'package:sandchart_mobile/features/market/data/datasources/market_engine_data_source.dart'
    as _i224;
import 'package:sandchart_mobile/features/market/data/repositories/market_repository_impl.dart'
    as _i974;
import 'package:sandchart_mobile/features/market/domain/repositories/market_repository.dart'
    as _i621;
import 'package:sandchart_mobile/features/market/domain/usecases/edit_watchlist.dart'
    as _i272;
import 'package:sandchart_mobile/features/market/domain/usecases/get_watchlist.dart'
    as _i299;
import 'package:sandchart_mobile/features/market/domain/usecases/get_watchlist_quotes.dart'
    as _i237;
import 'package:sandchart_mobile/features/market/domain/usecases/search_instruments.dart'
    as _i743;
import 'package:sandchart_mobile/features/market/domain/usecases/sync_instruments.dart'
    as _i903;
import 'package:sandchart_mobile/features/market/presentation/bloc/search_bloc.dart'
    as _i547;
import 'package:sandchart_mobile/features/market/presentation/cubit/watchlist_cubit.dart'
    as _i386;
import 'package:sandchart_mobile/features/replay/data/datasources/replay_device_files.dart'
    as _i696;
import 'package:sandchart_mobile/features/replay/data/datasources/replay_engine_data_source.dart'
    as _i417;
import 'package:sandchart_mobile/features/replay/data/repositories/replay_repository_impl.dart'
    as _i214;
import 'package:sandchart_mobile/features/replay/domain/repositories/replay_repository.dart'
    as _i351;
import 'package:sandchart_mobile/features/replay/domain/usecases/replay_file_usecases.dart'
    as _i725;
import 'package:sandchart_mobile/features/replay/domain/usecases/replay_session_usecases.dart'
    as _i840;
import 'package:sandchart_mobile/features/replay/domain/usecases/replay_trading_usecases.dart'
    as _i946;
import 'package:sandchart_mobile/features/replay/presentation/bloc/replay_bloc.dart'
    as _i926;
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
    gh.lazySingleton<_i448.IndicatorFilePicker>(
      () => _i219.FileSelectorIndicatorPicker(),
    );
    gh.lazySingleton<_i68.AlertNotifier>(() => _i492.LocalAlertNotifier());
    gh.lazySingleton<_i696.ReplayDeviceFiles>(
      () => _i696.ReplayDeviceFilesImpl(),
    );
    gh.factory<_i24.NotifyFiredAlert>(
      () => _i24.NotifyFiredAlert(gh<_i68.AlertNotifier>()),
    );
    gh.factory<_i166.WatchAlertTaps>(
      () => _i166.WatchAlertTaps(gh<_i68.AlertNotifier>()),
    );
    gh.lazySingleton<_i317.HostPolicy>(
      () => coreModule.hostPolicy(gh<_i527.EngineHandle>()),
    );
    gh.lazySingleton<_i417.ReplayDataSource>(
      () => _i417.ReplayEngineDataSource(gh<_i527.EngineHandle>()),
    );
    gh.lazySingleton<_i656.DrawingsDataSource>(
      () => _i656.DrawingsEngineDataSource(gh<_i527.EngineHandle>()),
    );
    gh.lazySingleton<_i11.SettingsDataSource>(
      () => _i11.SettingsEngineDataSource(gh<_i527.EngineHandle>()),
    );
    gh.lazySingleton<_i563.IndicatorsDataSource>(
      () => _i563.IndicatorsEngineDataSource(gh<_i527.EngineHandle>()),
    );
    gh.lazySingleton<_i224.MarketDataSource>(
      () => _i224.MarketEngineDataSource(gh<_i527.EngineHandle>()),
    );
    gh.lazySingleton<_i361.Dio>(() => coreModule.dio(gh<_i317.HostPolicy>()));
    gh.lazySingleton<_i351.ReplayRepository>(
      () => _i214.ReplayRepositoryImpl(
        gh<_i417.ReplayDataSource>(),
        gh<_i696.ReplayDeviceFiles>(),
      ),
    );
    gh.lazySingleton<_i776.ChartDataSource>(
      () => _i776.ChartEngineDataSource(gh<_i527.EngineHandle>()),
    );
    gh.lazySingleton<_i807.ConnectionDataSource>(
      () => _i807.ConnectionEngineDataSource(gh<_i527.EngineHandle>()),
    );
    gh.lazySingleton<_i421.AlertsDataSource>(
      () => _i421.AlertsEngineDataSource(gh<_i527.EngineHandle>()),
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
    gh.lazySingleton<_i94.AlertsRepository>(
      () => _i811.AlertsRepositoryImpl(gh<_i421.AlertsDataSource>()),
    );
    gh.lazySingleton<_i714.ModulesRepository>(
      () => _i328.ModulesRepositoryImpl(gh<_i11.SettingsDataSource>()),
    );
    gh.factory<_i725.ExportReplay>(
      () => _i725.ExportReplay(gh<_i351.ReplayRepository>()),
    );
    gh.factory<_i725.OpenReplayFile>(
      () => _i725.OpenReplayFile(gh<_i351.ReplayRepository>()),
    );
    gh.factory<_i725.PickReplayFile>(
      () => _i725.PickReplayFile(gh<_i351.ReplayRepository>()),
    );
    gh.factory<_i725.ShareReplay>(
      () => _i725.ShareReplay(gh<_i351.ReplayRepository>()),
    );
    gh.factory<_i840.LoadStartCandles>(
      () => _i840.LoadStartCandles(gh<_i351.ReplayRepository>()),
    );
    gh.factory<_i840.StartReplay>(
      () => _i840.StartReplay(gh<_i351.ReplayRepository>()),
    );
    gh.factory<_i840.StepReplay>(
      () => _i840.StepReplay(gh<_i351.ReplayRepository>()),
    );
    gh.factory<_i840.StepReplayUntilExit>(
      () => _i840.StepReplayUntilExit(gh<_i351.ReplayRepository>()),
    );
    gh.factory<_i840.LoadReplayState>(
      () => _i840.LoadReplayState(gh<_i351.ReplayRepository>()),
    );
    gh.factory<_i840.ExitReplay>(
      () => _i840.ExitReplay(gh<_i351.ReplayRepository>()),
    );
    gh.factory<_i946.SendReplayCommand>(
      () => _i946.SendReplayCommand(gh<_i351.ReplayRepository>()),
    );
    gh.factory<_i946.SetReplayAccount>(
      () => _i946.SetReplayAccount(gh<_i351.ReplayRepository>()),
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
    gh.lazySingleton<_i989.DrawingsRepository>(
      () => _i504.DrawingsRepositoryImpl(gh<_i656.DrawingsDataSource>()),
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
    gh.lazySingleton<_i448.IndicatorsRepository>(
      () => _i777.IndicatorsRepositoryImpl(gh<_i563.IndicatorsDataSource>()),
    );
    gh.lazySingleton<_i318.ChartRepository>(
      () => _i779.ChartRepositoryImpl(gh<_i776.ChartDataSource>()),
    );
    gh.factory<_i337.LoadDrawings>(
      () => _i337.LoadDrawings(gh<_i989.DrawingsRepository>()),
    );
    gh.factory<_i337.ApplyDrawingStep>(
      () => _i337.ApplyDrawingStep(gh<_i989.DrawingsRepository>()),
    );
    gh.factory<_i337.LoadPositionOutcomes>(
      () => _i337.LoadPositionOutcomes(gh<_i989.DrawingsRepository>()),
    );
    gh.lazySingleton<_i621.MarketRepository>(
      () => _i974.MarketRepositoryImpl(gh<_i224.MarketDataSource>()),
    );
    gh.factory<_i925.CreateAlert>(
      () => _i925.CreateAlert(
        gh<_i94.AlertsRepository>(),
        gh<_i68.AlertNotifier>(),
      ),
    );
    gh.factory<_i550.ConnectionCubit>(
      () => _i550.ConnectionCubit(gh<_i422.WatchConnectionStatus>()),
    );
    gh.factory<_i241.DeleteAlert>(
      () => _i241.DeleteAlert(gh<_i94.AlertsRepository>()),
    );
    gh.factory<_i633.RearmAlert>(
      () => _i633.RearmAlert(gh<_i94.AlertsRepository>()),
    );
    gh.factory<_i575.WatchAlerts>(
      () => _i575.WatchAlerts(gh<_i94.AlertsRepository>()),
    );
    gh.factory<_i407.WatchFiredAlerts>(
      () => _i407.WatchFiredAlerts(gh<_i94.AlertsRepository>()),
    );
    gh.factory<_i74.AboutCubit>(() => _i74.AboutCubit(gh<_i341.GetAppInfo>()));
    gh.factory<_i1023.DrawingsBloc>(
      () => _i1023.DrawingsBloc(
        gh<_i337.LoadDrawings>(),
        gh<_i337.ApplyDrawingStep>(),
        gh<_i337.LoadPositionOutcomes>(),
      ),
    );
    gh.factory<_i122.ModulesCubit>(
      () => _i122.ModulesCubit(
        gh<_i84.GetModules>(),
        gh<_i84.SetModuleEnabled>(),
        gh<_i84.ClearModuleData>(),
      ),
    );
    gh.factory<_i1046.LoadIndicatorCatalog>(
      () => _i1046.LoadIndicatorCatalog(gh<_i448.IndicatorsRepository>()),
    );
    gh.factory<_i1046.InstallIndicator>(
      () => _i1046.InstallIndicator(gh<_i448.IndicatorsRepository>()),
    );
    gh.factory<_i1046.UninstallIndicator>(
      () => _i1046.UninstallIndicator(gh<_i448.IndicatorsRepository>()),
    );
    gh.factory<_i639.LoadChartIndicators>(
      () => _i639.LoadChartIndicators(gh<_i448.IndicatorsRepository>()),
    );
    gh.factory<_i639.SaveChartIndicators>(
      () => _i639.SaveChartIndicators(gh<_i448.IndicatorsRepository>()),
    );
    gh.factory<_i639.NewChartIndicator>(
      () => _i639.NewChartIndicator(gh<_i448.IndicatorsRepository>()),
    );
    gh.factory<_i639.ComputeIndicators>(
      () => _i639.ComputeIndicators(gh<_i448.IndicatorsRepository>()),
    );
    gh.factory<_i272.AddToWatchlist>(
      () => _i272.AddToWatchlist(gh<_i621.MarketRepository>()),
    );
    gh.factory<_i272.RemoveFromWatchlist>(
      () => _i272.RemoveFromWatchlist(gh<_i621.MarketRepository>()),
    );
    gh.factory<_i272.MoveInWatchlist>(
      () => _i272.MoveInWatchlist(gh<_i621.MarketRepository>()),
    );
    gh.factory<_i299.GetWatchlist>(
      () => _i299.GetWatchlist(gh<_i621.MarketRepository>()),
    );
    gh.factory<_i237.GetWatchlistQuotes>(
      () => _i237.GetWatchlistQuotes(gh<_i621.MarketRepository>()),
    );
    gh.factory<_i743.SearchInstruments>(
      () => _i743.SearchInstruments(gh<_i621.MarketRepository>()),
    );
    gh.factory<_i903.SyncInstruments>(
      () => _i903.SyncInstruments(gh<_i621.MarketRepository>()),
    );
    gh.factory<_i1046.PickIndicatorFile>(
      () => _i1046.PickIndicatorFile(
        gh<_i448.IndicatorFilePicker>(),
        gh<_i448.IndicatorsRepository>(),
      ),
    );
    gh.factory<_i926.ReplayBloc>(
      () => _i926.ReplayBloc(
        gh<_i840.LoadStartCandles>(),
        gh<_i840.StartReplay>(),
        gh<_i840.StepReplay>(),
        gh<_i840.StepReplayUntilExit>(),
        gh<_i840.LoadReplayState>(),
        gh<_i946.SendReplayCommand>(),
        gh<_i946.SetReplayAccount>(),
        gh<_i725.ShareReplay>(),
        gh<_i725.PickReplayFile>(),
        gh<_i725.OpenReplayFile>(),
        gh<_i840.ExitReplay>(),
      ),
    );
    gh.factory<_i280.GetLastChart>(
      () => _i280.GetLastChart(gh<_i318.ChartRepository>()),
    );
    gh.factory<_i280.SaveLastChart>(
      () => _i280.SaveLastChart(gh<_i318.ChartRepository>()),
    );
    gh.factory<_i1058.LoadCandles>(
      () => _i1058.LoadCandles(gh<_i318.ChartRepository>()),
    );
    gh.factory<_i1022.LoadOlderCandles>(
      () => _i1022.LoadOlderCandles(gh<_i318.ChartRepository>()),
    );
    gh.factory<_i493.WatchLiveCandles>(
      () => _i493.WatchLiveCandles(gh<_i318.ChartRepository>()),
    );
    gh.factory<_i95.IndicatorsCubit>(
      () => _i95.IndicatorsCubit(
        gh<_i1046.LoadIndicatorCatalog>(),
        gh<_i639.LoadChartIndicators>(),
        gh<_i639.SaveChartIndicators>(),
        gh<_i639.NewChartIndicator>(),
        gh<_i639.ComputeIndicators>(),
        gh<_i1046.PickIndicatorFile>(),
        gh<_i1046.InstallIndicator>(),
        gh<_i1046.UninstallIndicator>(),
      ),
    );
    gh.factory<_i882.AlertsCubit>(
      () => _i882.AlertsCubit(
        gh<_i575.WatchAlerts>(),
        gh<_i407.WatchFiredAlerts>(),
        gh<_i166.WatchAlertTaps>(),
        gh<_i925.CreateAlert>(),
        gh<_i241.DeleteAlert>(),
        gh<_i633.RearmAlert>(),
        gh<_i24.NotifyFiredAlert>(),
      ),
    );
    gh.factory<_i547.SearchBloc>(
      () => _i547.SearchBloc(
        gh<_i743.SearchInstruments>(),
        gh<_i903.SyncInstruments>(),
      ),
    );
    gh.factory<_i269.ChartBloc>(
      () => _i269.ChartBloc(
        gh<_i1058.LoadCandles>(),
        gh<_i1022.LoadOlderCandles>(),
        gh<_i493.WatchLiveCandles>(),
        gh<_i280.SaveLastChart>(),
      ),
    );
    gh.factory<_i386.WatchlistCubit>(
      () => _i386.WatchlistCubit(
        gh<_i299.GetWatchlist>(),
        gh<_i237.GetWatchlistQuotes>(),
        gh<_i272.AddToWatchlist>(),
        gh<_i272.RemoveFromWatchlist>(),
        gh<_i272.MoveInWatchlist>(),
        gh<_i280.GetLastChart>(),
      ),
    );
    return this;
  }
}

class _$CoreModule extends _i67.CoreModule {}
