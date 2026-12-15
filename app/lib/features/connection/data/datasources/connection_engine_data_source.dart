import 'package:injectable/injectable.dart';
import 'package:sandchart_bridge/sandchart_bridge.dart';

import 'package:sandchart_mobile/core/engine/engine_handle.dart';

abstract interface class ConnectionDataSource {
  Stream<ConnectionDto> watch();
}

@LazySingleton(as: ConnectionDataSource)
class ConnectionEngineDataSource implements ConnectionDataSource {
  ConnectionEngineDataSource(this._handle);

  final EngineHandle _handle;
  Stream<ConnectionDto>? _shared;

  /// One bridge subscription shared by every listener.
  @override
  Stream<ConnectionDto> watch() =>
      _shared ??= _handle.engine.watchConnection().asBroadcastStream();
}
