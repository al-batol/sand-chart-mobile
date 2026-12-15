import 'package:fpdart/fpdart.dart';

import 'package:sandchart_mobile/core/error/failures.dart';
import 'package:sandchart_mobile/features/chart/domain/entities/candle_page.dart';
import 'package:sandchart_mobile/features/chart/domain/entities/instrument.dart';
import 'package:sandchart_mobile/features/chart/domain/entities/last_chart.dart';
import 'package:sandchart_mobile/features/chart/domain/entities/live_update.dart';
import 'package:sandchart_mobile/features/chart/domain/entities/timeframe.dart';

abstract interface class ChartRepository {
  /// The newest page when [before] is `null`, otherwise the page that ends
  /// just before [before] (ms). The engine serves its cache first.
  Future<Either<Failure, CandlePage>> loadCandles(
    InstrumentId id,
    Timeframe timeframe, {
    int? before,
  });

  /// Live updates until the subscription is cancelled. A failure to start
  /// arrives as one `Left`, then the stream ends.
  Stream<Either<Failure, LiveUpdate>> watchLive(
    InstrumentId id,
    Timeframe timeframe,
  );

  Future<Either<Failure, LastChart>> lastChart();

  Future<Either<Failure, Unit>> saveLastChart(
    InstrumentId id,
    Timeframe timeframe,
  );
}
