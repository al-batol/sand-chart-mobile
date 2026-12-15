import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';
import 'package:sandchart_bridge/sandchart_bridge.dart';

import 'package:sandchart_mobile/core/engine/bridge_failure.dart';
import 'package:sandchart_mobile/core/error/failures.dart';
import 'package:sandchart_mobile/features/settings/data/datasources/settings_engine_data_source.dart';
import 'package:sandchart_mobile/features/settings/domain/entities/engine_module.dart';
import 'package:sandchart_mobile/features/settings/domain/repositories/modules_repository.dart';

@LazySingleton(as: ModulesRepository)
class ModulesRepositoryImpl implements ModulesRepository {
  const ModulesRepositoryImpl(this._source);

  final SettingsDataSource _source;

  static EngineModule mapModule(ModuleDto d) => EngineModule(
    id: d.id,
    switchKind: switch (d.switchKind) {
      ModuleSwitchDto.fixed => ModuleSwitch.fixed,
      ModuleSwitchDto.defaultOn => ModuleSwitch.defaultOn,
      ModuleSwitchDto.optIn => ModuleSwitch.optIn,
    },
    enabled: d.enabled,
    cachedCandles: d.candles.toInt(),
    hosts: [
      for (final h in d.hosts)
        ModuleHost(
          scheme: h.scheme,
          name: h.name,
          port: h.port,
          role: switch (h.role) {
            HostRoleDto.primary => HostRole.primary,
            HostRoleDto.fallback => HostRole.fallback,
            HostRoleDto.onDemand => HostRole.onDemand,
          },
          purpose: h.purpose,
        ),
    ],
    sources: d.sources,
  );

  @override
  Future<Either<Failure, List<EngineModule>>> modules() async {
    try {
      return Right((await _source.modules()).map(mapModule).toList());
    } on Object catch (e) {
      return Left(failureFromError(e));
    }
  }

  @override
  Future<Either<Failure, Unit>> setEnabled(
    String id, {
    required bool enabled,
  }) async {
    try {
      await _source.setModuleEnabled(id, enabled: enabled);
      return const Right(unit);
    } on Object catch (e) {
      return Left(failureFromError(e));
    }
  }

  @override
  Future<Either<Failure, int>> clearData(String id) async {
    try {
      return Right((await _source.clearModuleData(id)).toInt());
    } on Object catch (e) {
      return Left(failureFromError(e));
    }
  }
}
