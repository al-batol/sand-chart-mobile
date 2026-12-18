import 'dart:io';

import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import 'package:sandchart_mobile/core/engine/bridge_failure.dart';
import 'package:sandchart_mobile/core/error/failures.dart';
import 'package:sandchart_mobile/features/chart/domain/entities/candle_page.dart';
import 'package:sandchart_mobile/features/chart/domain/entities/instrument.dart';
import 'package:sandchart_mobile/features/chart/domain/entities/timeframe.dart';
import 'package:sandchart_mobile/features/replay/data/datasources/replay_device_files.dart';
import 'package:sandchart_mobile/features/replay/data/datasources/replay_engine_data_source.dart';
import 'package:sandchart_mobile/features/replay/data/models/replay_mappers.dart';
import 'package:sandchart_mobile/features/replay/domain/entities/replay_command.dart';
import 'package:sandchart_mobile/features/replay/domain/entities/replay_snapshot.dart';
import 'package:sandchart_mobile/features/replay/domain/repositories/replay_repository.dart';
import 'package:sandchart_mobile/features/replay/domain/usecases/replay_file_usecases.dart';

@LazySingleton(as: ReplayRepository)
class ReplayRepositoryImpl implements ReplayRepository {
  const ReplayRepositoryImpl(this._source, this._files);

  final ReplayDataSource _source;
  final ReplayDeviceFiles _files;

  /// Runs [call]; any throw (bridge error, unknown code) becomes a Failure.
  Future<Either<Failure, T>> _guard<T>(Future<T> Function() call) async {
    try {
      return Right(await call());
    } on FormatException catch (e) {
      return Left(UnexpectedFailure('bad replay state: ${e.message}'));
    } on FileSystemException catch (e) {
      return Left(InvalidInputFailure(e.message));
    } on Object catch (e) {
      return Left(failureFromError(e));
    }
  }

  @override
  Future<Either<Failure, CandlePage>> loadStartCandles(
    InstrumentId id,
    Timeframe timeframe, {
    int? before,
  }) => _guard(
    () async => ReplayMappers.page(
      await _source.loadChart(
        source: id.source,
        symbol: id.symbol,
        timeframe: timeframe.code,
        before: before,
      ),
    ),
  );

  @override
  Future<Either<Failure, ReplaySnapshot>> start(
    InstrumentId id,
    Timeframe base,
    int startTime,
  ) => _guard(
    () async => ReplayMappers.snapshot(
      await _source.start(
        source: id.source,
        symbol: id.symbol,
        base: base.code,
        startTime: startTime,
      ),
    ),
  );

  @override
  Future<Either<Failure, ReplaySnapshot>> startNear(
    InstrumentId id,
    Timeframe base,
    int time,
  ) => _guard(
    () async => ReplayMappers.snapshot(
      await _source.startNear(
        source: id.source,
        symbol: id.symbol,
        base: base.code,
        time: time,
      ),
    ),
  );

  @override
  Future<Either<Failure, int>> step(int bars) =>
      _guard(() => _source.step(bars));

  @override
  Future<Either<Failure, ReplayStepResult>> stepUntilExit(int maxBars) =>
      _guard(
        () async => ReplayMappers.step(await _source.stepUntilExit(maxBars)),
      );

  @override
  Future<Either<Failure, ReplaySnapshot>> state(
    Timeframe timeframe, {
    int cursor = 0,
    int tradesFrom = 0,
  }) => _guard(
    () async => ReplayMappers.snapshot(
      await _source.state(
        timeframe: timeframe.code,
        cursor: cursor,
        tradesFrom: tradesFrom,
      ),
    ),
  );

  @override
  Future<Either<Failure, Unit>> command(int cut, ReplayCommand command) =>
      _guard(() async {
        switch (command) {
          case PlaceOrder(
            :final side,
            :final type,
            :final qty,
            :final price,
            :final stop,
            :final take,
          ):
            await _source.order(
              cut: cut,
              side: ReplayMappers.toOrderSide(side),
              type: ReplayMappers.toOrderType(type),
              qty: qty,
              price: price,
              stop: stop,
              take: take,
            );
          case CancelOrder(:final id):
            await _source.cancel(cut: cut, id: id);
          case ModifyOrder(:final id, :final price, :final qty):
            await _source.modify(cut: cut, id: id, price: price, qty: qty);
          case ProtectPosition(:final stop, :final take, :final removeTake):
            await _source.protect(
              cut: cut,
              stop: stop,
              take: take,
              noTake: removeTake,
            );
          case ClosePosition():
            await _source.close(cut: cut);
        }
        return unit;
      });

  @override
  Future<Either<Failure, Unit>> setAccount({
    required int balance,
    required int feePpm,
  }) => _guard(() async {
    await _source.setAccount(balance: balance, feePpm: feePpm);
    return unit;
  });

  @override
  Future<Either<Failure, ReplayFileData>> export() => _guard(
    () async => ReplayFileData(
      name: await _source.fileName(),
      bytes: await _source.export(),
    ),
  );

  @override
  Future<Either<Failure, ReplaySnapshot>> open(List<int> bytes) =>
      _guard(() async => ReplayMappers.snapshot(await _source.open(bytes)));

  @override
  Future<Either<Failure, Unit>> exit() => _guard(() async {
    await _source.exit();
    return unit;
  });

  @override
  Future<Either<Failure, List<int>?>> pickFile() =>
      _guard(() => _files.pick(maxBytes: OpenReplayFile.maxBytes));

  @override
  Future<Either<Failure, bool>> shareFile(
    ReplayFileData file, {
    (double, double, double, double)? origin,
  }) => _guard(() => _files.share(file.name, file.bytes, origin: origin));
}
