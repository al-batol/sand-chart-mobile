import 'dart:typed_data';

import 'package:injectable/injectable.dart';
import 'package:sandchart_bridge/sandchart_bridge.dart';

import 'package:sandchart_mobile/core/engine/engine_handle.dart';

/// Indicator calls on the Rust engine. Returns bridge types and may throw
/// [BridgeError]; the repository maps both.
abstract interface class IndicatorsDataSource {
  Future<IndicatorListDto> list();

  Future<InspectionDto> inspect(Uint8List bytes);

  Future<IndicatorInfoDto> install(Uint8List bytes);

  Future<void> remove(String id);

  Future<List<IndicatorInstanceDto>> chartIndicators();

  Future<void> setChartIndicators(List<IndicatorInstanceDto> items);

  Future<List<IndicatorResultDto>> compute(
    String source,
    String symbol,
    String timeframe,
    int fromTime,
  );
}

@LazySingleton(as: IndicatorsDataSource)
class IndicatorsEngineDataSource implements IndicatorsDataSource {
  IndicatorsEngineDataSource(this._handle);

  final EngineHandle _handle;

  @override
  Future<IndicatorListDto> list() => _handle.engine.indicators();

  @override
  Future<InspectionDto> inspect(Uint8List bytes) =>
      _handle.engine.inspectIndicator(bytes: bytes);

  @override
  Future<IndicatorInfoDto> install(Uint8List bytes) =>
      _handle.engine.installIndicator(bytes: bytes);

  @override
  Future<void> remove(String id) => _handle.engine.removeIndicator(id: id);

  @override
  Future<List<IndicatorInstanceDto>> chartIndicators() =>
      _handle.engine.chartIndicators();

  @override
  Future<void> setChartIndicators(List<IndicatorInstanceDto> items) =>
      _handle.engine.setChartIndicators(items: items);

  @override
  Future<List<IndicatorResultDto>> compute(
    String source,
    String symbol,
    String timeframe,
    int fromTime,
  ) => _handle.engine.computeIndicators(
    source: source,
    symbol: symbol,
    timeframe: timeframe,
    fromTime: fromTime,
  );
}
