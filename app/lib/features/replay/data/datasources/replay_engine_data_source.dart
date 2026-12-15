import 'package:injectable/injectable.dart';
import 'package:sandchart_bridge/sandchart_bridge.dart';

import 'package:sandchart_mobile/core/engine/engine_handle.dart';

/// The replay feature's calls into the engine. Throws `BridgeError`; the
/// repository maps it to a `Failure`.
abstract interface class ReplayDataSource {
  /// A page of chart bars to pick a start from; the engine caches them, so
  /// a bar shown here can start a replay.
  Future<ChartPageDto> loadChart({
    required String source,
    required String symbol,
    required String timeframe,
    int? before,
  });

  Future<ReplayStateDto> start({
    required String source,
    required String symbol,
    required String base,
    required int startTime,
  });

  Future<ReplayStateDto> startNear({
    required String source,
    required String symbol,
    required String base,
    required int time,
  });

  Future<int> step(int bars);

  Future<ReplayStepDto> stepUntilExit(int maxBars);

  Future<ReplayStateDto> state({
    required String timeframe,
    required int cursor,
    required int tradesFrom,
  });

  Future<void> order({
    required int cut,
    required ReplayOrderSide side,
    required ReplayOrderType type,
    required int qty,
    int? price,
    int? stop,
    int? take,
  });

  Future<void> cancel({required int cut, required int id});

  Future<void> modify({
    required int cut,
    required int id,
    int? price,
    int? qty,
  });

  Future<void> protect({
    required int cut,
    required bool noTake,
    int? stop,
    int? take,
  });

  Future<void> close({required int cut});

  Future<void> setAccount({required int balance, required int feePpm});

  Future<String> fileName();

  Future<List<int>> export();

  Future<ReplayStateDto> open(List<int> bytes);

  Future<void> exit();
}

@LazySingleton(as: ReplayDataSource)
class ReplayEngineDataSource implements ReplayDataSource {
  ReplayEngineDataSource(this._handle);

  final EngineHandle _handle;

  SandchartEngine get _engine => _handle.engine;

  @override
  Future<ChartPageDto> loadChart({
    required String source,
    required String symbol,
    required String timeframe,
    int? before,
  }) => _engine.loadChart(
    source: source,
    symbol: symbol,
    timeframe: timeframe,
    before: before,
  );

  @override
  Future<ReplayStateDto> start({
    required String source,
    required String symbol,
    required String base,
    required int startTime,
  }) => _engine.replayStart(
    source: source,
    symbol: symbol,
    base: base,
    startTime: startTime,
  );

  @override
  Future<ReplayStateDto> startNear({
    required String source,
    required String symbol,
    required String base,
    required int time,
  }) => _engine.replayStartNear(
    source: source,
    symbol: symbol,
    base: base,
    time: time,
  );

  @override
  Future<int> step(int bars) => _engine.replayStep(n: bars);

  @override
  Future<ReplayStepDto> stepUntilExit(int maxBars) =>
      _engine.replayStepUntilExit(maxBars: maxBars);

  @override
  Future<ReplayStateDto> state({
    required String timeframe,
    required int cursor,
    required int tradesFrom,
  }) => _engine.replayState(
    timeframe: timeframe,
    cursor: cursor,
    tradesFrom: tradesFrom,
  );

  @override
  Future<void> order({
    required int cut,
    required ReplayOrderSide side,
    required ReplayOrderType type,
    required int qty,
    int? price,
    int? stop,
    int? take,
  }) => _engine.replayOrder(
    cut: cut,
    side: side,
    orderType: type,
    qty: qty,
    price: price,
    stop: stop,
    take: take,
  );

  @override
  Future<void> cancel({required int cut, required int id}) =>
      _engine.replayCancel(cut: cut, id: id);

  @override
  Future<void> modify({
    required int cut,
    required int id,
    int? price,
    int? qty,
  }) => _engine.replayModify(cut: cut, id: id, price: price, qty: qty);

  @override
  Future<void> protect({
    required int cut,
    required bool noTake,
    int? stop,
    int? take,
  }) => _engine.replayProtect(cut: cut, stop: stop, take: take, noTake: noTake);

  @override
  Future<void> close({required int cut}) => _engine.replayClose(cut: cut);

  @override
  Future<void> setAccount({required int balance, required int feePpm}) =>
      _engine.replaySetAccount(balance: balance, feePpm: feePpm);

  @override
  Future<String> fileName() => _engine.replayFileName();

  @override
  Future<List<int>> export() => _engine.replayExport();

  @override
  Future<ReplayStateDto> open(List<int> bytes) =>
      _engine.replayOpen(bytes: bytes);

  @override
  Future<void> exit() => _engine.replayExit();
}
