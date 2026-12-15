import 'package:injectable/injectable.dart';
import 'package:sandchart_bridge/sandchart_bridge.dart';

import 'package:sandchart_mobile/core/engine/engine_handle.dart';

/// Settings and modules from the engine. May throw [BridgeError].
abstract interface class SettingsDataSource {
  Future<List<SettingDto>> settings();
  Future<void> setSetting(String key, String valueJson);
  Stream<List<SettingDto>> watchSettings();
  Future<List<ModuleDto>> modules();
  Future<void> setModuleEnabled(String id, {required bool enabled});
  Future<BigInt> clearModuleData(String id);
}

@LazySingleton(as: SettingsDataSource)
class SettingsEngineDataSource implements SettingsDataSource {
  SettingsEngineDataSource(this._handle);

  final EngineHandle _handle;
  Stream<List<SettingDto>>? _changes;

  SandchartEngine get _engine => _handle.engine;

  @override
  Future<List<SettingDto>> settings() => _engine.settings();

  @override
  Future<void> setSetting(String key, String valueJson) =>
      _engine.setSetting(key: key, valueJson: valueJson);

  /// One bridge subscription shared by every listener.
  @override
  Stream<List<SettingDto>> watchSettings() =>
      _changes ??= _engine.watchSettings().asBroadcastStream();

  @override
  Future<List<ModuleDto>> modules() => _engine.modules();

  @override
  Future<void> setModuleEnabled(String id, {required bool enabled}) =>
      _engine.setModuleEnabled(id: id, enabled: enabled);

  @override
  Future<BigInt> clearModuleData(String id) => _engine.clearModuleData(id: id);
}
