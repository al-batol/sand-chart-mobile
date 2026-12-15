import 'package:injectable/injectable.dart';
import 'package:sandchart_bridge/sandchart_bridge.dart';

import 'package:sandchart_mobile/core/engine/engine_handle.dart';

/// Alert calls on the Rust engine. Returns bridge types and may throw
/// [BridgeError]; the repository maps both.
abstract interface class AlertsDataSource {
  Future<List<AlertDto>> list();

  Future<AlertDto> set(NewAlertDto alert);

  Future<AlertDto> rearm(String id);

  Future<void> delete(String id);

  /// One engine subscription shared by every listener.
  Stream<AlertEventDto> events();
}

@LazySingleton(as: AlertsDataSource)
class AlertsEngineDataSource implements AlertsDataSource {
  AlertsEngineDataSource(this._handle);

  final EngineHandle _handle;
  Stream<AlertEventDto>? _events;

  @override
  Future<List<AlertDto>> list() => _handle.engine.listAlerts();

  @override
  Future<AlertDto> set(NewAlertDto alert) =>
      _handle.engine.setAlert(alert: alert);

  @override
  Future<AlertDto> rearm(String id) => _handle.engine.rearmAlert(id: id);

  @override
  Future<void> delete(String id) => _handle.engine.deleteAlert(id: id);

  @override
  Stream<AlertEventDto> events() =>
      _events ??= _handle.engine.watchAlerts().asBroadcastStream();
}
