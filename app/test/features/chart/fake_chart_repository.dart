import 'package:fpdart/fpdart.dart';

import 'package:sandchart_mobile/core/di/injection.dart';
import 'package:sandchart_mobile/core/error/failures.dart';
import 'package:sandchart_mobile/features/chart/domain/entities/candle.dart';
import 'package:sandchart_mobile/features/chart/domain/entities/candle_page.dart';
import 'package:sandchart_mobile/features/chart/domain/entities/instrument.dart';
import 'package:sandchart_mobile/features/chart/domain/entities/last_chart.dart';
import 'package:sandchart_mobile/features/chart/domain/entities/live_update.dart';
import 'package:sandchart_mobile/features/chart/domain/entities/timeframe.dart';
import 'package:sandchart_mobile/features/chart/domain/repositories/chart_repository.dart';
import 'package:sandchart_mobile/features/chart/domain/usecases/last_chart_usecases.dart';
import 'package:sandchart_mobile/features/chart/domain/usecases/load_candles.dart';
import 'package:sandchart_mobile/features/chart/domain/usecases/load_older_candles.dart';
import 'package:sandchart_mobile/features/chart/domain/usecases/watch_live_candles.dart';
import 'package:sandchart_mobile/features/chart/presentation/bloc/chart_bloc.dart';

import '../drawings/fake_drawings_repository.dart';
import '../indicators/fake_indicators_repository.dart';

/// An engine-free chart repository for app-level widget tests: 50 hourly
/// bars of any `<BASE>USDT` pair, at the history start, and no live updates.
class FakeChartRepository implements ChartRepository {
  @override
  Future<Either<Failure, CandlePage>> loadCandles(
    InstrumentId id,
    Timeframe timeframe, {
    int? before,
  }) async => Right(
    CandlePage(
      instrument: Instrument(
        id: id,
        base: id.symbol.replaceAll('USDT', ''),
        quote: 'USDT',
        priceScale: 2,
        qtyScale: 3,
      ),
      candles: [
        for (var i = 0; i < 50; i++)
          Candle(
            openTime: 1700000000000 + i * 3600000,
            open: 10000 + i * 10,
            high: 10050 + i * 10,
            low: 9950 + i * 10,
            close: 10020 + i * 10,
            volume: 1000,
          ),
      ],
      atHistoryStart: true,
    ),
  );

  @override
  Stream<Either<Failure, LiveUpdate>> watchLive(
    InstrumentId id,
    Timeframe timeframe,
  ) => const Stream.empty();

  @override
  Future<Either<Failure, LastChart>> lastChart() async =>
      const Right(LastChart(id: null, timeframe: Timeframe.h1, restore: true));

  @override
  Future<Either<Failure, Unit>> saveLastChart(
    InstrumentId id,
    Timeframe timeframe,
  ) async => const Right(unit);
}

/// Registers a [ChartBloc] over [FakeChartRepository] in get_it.
/// Also registers a drawings bloc over an in-memory store and the chart's
/// indicators over an empty fake.
void registerFakeChartBloc() {
  registerFakeDrawingsBloc();
  registerFakeIndicatorsCubit();
  final repo = FakeChartRepository();
  getIt.registerFactory<ChartBloc>(
    () => ChartBloc(
      LoadCandles(repo),
      LoadOlderCandles(repo),
      WatchLiveCandles(repo),
      SaveLastChart(repo),
    ),
  );
}
