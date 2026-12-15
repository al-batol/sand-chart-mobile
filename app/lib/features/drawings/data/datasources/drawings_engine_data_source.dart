import 'package:injectable/injectable.dart';
import 'package:sandchart_bridge/sandchart_bridge.dart';

import 'package:sandchart_mobile/core/engine/engine_handle.dart';

/// Drawing calls on the Rust engine. Returns bridge types and may throw
/// [BridgeError]; the repository maps both.
abstract interface class DrawingsDataSource {
  Future<List<DrawingDto>> list(String source, String symbol);

  Future<List<DrawingDto>> save(List<DrawingDto> drawings);

  Future<void> delete(List<String> ids);

  Future<List<PositionOutcomeDto>> outcomes(
    String source,
    String symbol,
    String timeframe,
    List<PositionDto> positions,
  );
}

@LazySingleton(as: DrawingsDataSource)
class DrawingsEngineDataSource implements DrawingsDataSource {
  DrawingsEngineDataSource(this._handle);

  final EngineHandle _handle;

  @override
  Future<List<DrawingDto>> list(String source, String symbol) =>
      _handle.engine.listDrawings(source: source, symbol: symbol);

  @override
  Future<List<DrawingDto>> save(List<DrawingDto> drawings) =>
      _handle.engine.saveDrawings(drawings: drawings);

  @override
  Future<void> delete(List<String> ids) =>
      _handle.engine.deleteDrawings(ids: ids);

  @override
  Future<List<PositionOutcomeDto>> outcomes(
    String source,
    String symbol,
    String timeframe,
    List<PositionDto> positions,
  ) => _handle.engine.positionOutcomes(
    source: source,
    symbol: symbol,
    timeframe: timeframe,
    positions: positions,
  );
}
