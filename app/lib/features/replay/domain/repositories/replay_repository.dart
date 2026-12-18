import 'package:fpdart/fpdart.dart';

import 'package:sandchart_mobile/core/error/failures.dart';
import 'package:sandchart_mobile/features/chart/domain/entities/candle_page.dart';
import 'package:sandchart_mobile/features/chart/domain/entities/instrument.dart';
import 'package:sandchart_mobile/features/chart/domain/entities/timeframe.dart';
import 'package:sandchart_mobile/features/replay/domain/entities/replay_command.dart';
import 'package:sandchart_mobile/features/replay/domain/entities/replay_snapshot.dart';

/// The engine's one replay session. Every number comes from the engine; a
/// refusal (wrong cut, not enough funds, a damaged file) is an
/// `InvalidInputFailure` carrying the engine's message.
abstract interface class ReplayRepository {
  /// A page of [timeframe] bars to pick a start from: the newest when
  /// [before] is `null`, else the page ending before it.
  Future<Either<Failure, CandlePage>> loadStartCandles(
    InstrumentId id,
    Timeframe timeframe, {
    int? before,
  });

  /// Starts at the cached bar of [base] that opens at [startTime].
  Future<Either<Failure, ReplaySnapshot>> start(
    InstrumentId id,
    Timeframe base,
    int startTime,
  );

  /// Starts at the first bar opening at or after [time], loading history.
  Future<Either<Failure, ReplaySnapshot>> startNear(
    InstrumentId id,
    Timeframe base,
    int time,
  );

  /// Reveals up to [bars] base bars; returns the new cut.
  Future<Either<Failure, int>> step(int bars);

  /// Reveals bars until the open trade exits, at most [maxBars].
  Future<Either<Failure, ReplayStepResult>> stepUntilExit(int maxBars);

  /// The session as a chart of [timeframe] shows it, bars from [cursor] and
  /// trades from [tradesFrom] on.
  Future<Either<Failure, ReplaySnapshot>> state(
    Timeframe timeframe, {
    int cursor = 0,
    int tradesFrom = 0,
  });

  /// A trade action given at [cut], the cut on screen.
  Future<Either<Failure, Unit>> command(int cut, ReplayCommand command);

  /// Balance (quote price ticks) and fee (ppm); refused after an order.
  Future<Either<Failure, Unit>> setAccount({
    required int balance,
    required int feePpm,
  });

  Future<Either<Failure, ReplayFileData>> export();

  Future<Either<Failure, ReplaySnapshot>> open(List<int> bytes);

  Future<Either<Failure, Unit>> exit();

  /// A `.replay` file picked on the device; `null` when cancelled.
  Future<Either<Failure, List<int>?>> pickFile();

  /// Hands [file] to the share sheet; true when the user shared it.
  /// [origin] anchors the sheet on tablets (left, top, width, height).
  Future<Either<Failure, bool>> shareFile(
    ReplayFileData file, {
    (double, double, double, double)? origin,
  });
}
