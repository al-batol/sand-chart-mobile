import 'package:path_provider/path_provider.dart';
import 'package:sandchart_bridge/sandchart_bridge.dart';

/// Owns the one [SandchartEngine] of the app process.
///
/// Opened once at start-up (`bootstrap.dart`) and registered in get_it.
/// Only data sources (`features/*/data/datasources/`) and this folder touch
/// it; everything above talks to repositories.
class EngineHandle {
  EngineHandle(this.engine);

  final SandchartEngine engine;

  /// Loads the native library and opens the database in the app support
  /// folder, with compiled indicators cached in the OS cache folder.
  static Future<EngineHandle> open() async {
    await initSandchartBridge();
    final support = await getApplicationSupportDirectory();
    final cache = await getApplicationCacheDirectory();
    final engine = await SandchartEngine.open(
      dataDir: support.path,
      cacheDir: '${cache.path}/indicators',
    );
    return EngineHandle(engine);
  }
}
