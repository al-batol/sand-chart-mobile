import 'package:injectable/injectable.dart';
import 'package:sandchart_bridge/sandchart_bridge.dart' as bridge;

/// Reads versions from the Rust bridge. Data sources are the only classes that
/// call the bridge; they return bridge types or plain values and may throw.
abstract interface class AppInfoDataSource {
  String bridgeVersion();
  String coreRevision();
}

@LazySingleton(as: AppInfoDataSource)
class AppInfoEngineDataSource implements AppInfoDataSource {
  @override
  String bridgeVersion() => bridge.bridgeVersion();

  @override
  String coreRevision() => bridge.coreRevision();
}
