import 'package:injectable/injectable.dart';
import 'package:sandchart_bridge/sandchart_bridge.dart';

import 'package:sandchart_mobile/core/engine/engine_handle.dart';

/// The chart's calls into the engine. Throws `BridgeError`; the repository
/// maps it to a `Failure`.
abstract interface class ChartDataSource {
  Future<ChartPageDto> loadChart({
    required String source,
    required String symbol,
    required String timeframe,
    int? before,
  });

  Stream<LiveEventDto> watchLive({
    required String source,
    required String symbol,
    required String timeframe,
  });

  Future<LastChartDto> lastChart();

  Future<void> setLastChart({
    required String instrument,
    required String timeframe,
  });
}

@LazySingleton(as: ChartDataSource)
class ChartEngineDataSource implements ChartDataSource {
  ChartEngineDataSource(this._handle);

  final EngineHandle _handle;

  @override
  Future<ChartPageDto> loadChart({
    required String source,
    required String symbol,
    required String timeframe,
    int? before,
  }) => _handle.engine.loadChart(
    source: source,
    symbol: symbol,
    timeframe: timeframe,
    before: before,
  );

  /// One bridge subscription per listener: each chart page has its own.
  @override
  Stream<LiveEventDto> watchLive({
    required String source,
    required String symbol,
    required String timeframe,
  }) => _handle.engine.watchLive(
    source: source,
    symbol: symbol,
    timeframe: timeframe,
  );

  @override
  Future<LastChartDto> lastChart() => _handle.engine.lastChart();

  @override
  Future<void> setLastChart({
    required String instrument,
    required String timeframe,
  }) =>
      _handle.engine.setLastChart(instrument: instrument, timeframe: timeframe);
}
