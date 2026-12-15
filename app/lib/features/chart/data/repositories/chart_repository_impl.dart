import 'dart:async';

import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';
import 'package:sandchart_bridge/sandchart_bridge.dart';

import 'package:sandchart_mobile/core/engine/bridge_failure.dart';
import 'package:sandchart_mobile/core/error/failures.dart';
import 'package:sandchart_mobile/features/chart/data/datasources/chart_engine_data_source.dart';
import 'package:sandchart_mobile/features/chart/data/models/chart_mappers.dart';
import 'package:sandchart_mobile/features/chart/domain/entities/candle_page.dart';
import 'package:sandchart_mobile/features/chart/domain/entities/instrument.dart';
import 'package:sandchart_mobile/features/chart/domain/entities/last_chart.dart';
import 'package:sandchart_mobile/features/chart/domain/entities/live_update.dart';
import 'package:sandchart_mobile/features/chart/domain/entities/timeframe.dart';
import 'package:sandchart_mobile/features/chart/domain/repositories/chart_repository.dart';

@LazySingleton(as: ChartRepository)
class ChartRepositoryImpl implements ChartRepository {
  const ChartRepositoryImpl(this._source);

  final ChartDataSource _source;

  @override
  Future<Either<Failure, CandlePage>> loadCandles(
    InstrumentId id,
    Timeframe timeframe, {
    int? before,
  }) async {
    try {
      final dto = await _source.loadChart(
        source: id.source,
        symbol: id.symbol,
        timeframe: timeframe.code,
        before: before,
      );
      return Right(ChartMappers.page(dto));
    } on Object catch (e) {
      return Left(failureFromError(e));
    }
  }

  @override
  Stream<Either<Failure, LiveUpdate>> watchLive(
    InstrumentId id,
    Timeframe timeframe,
  ) {
    final Stream<LiveEventDto> events;
    try {
      events = _source.watchLive(
        source: id.source,
        symbol: id.symbol,
        timeframe: timeframe.code,
      );
    } on Object catch (e) {
      return Stream.value(Left(failureFromError(e)));
    }
    return events.transform(
      StreamTransformer<LiveEventDto, Either<Failure, LiveUpdate>>.fromHandlers(
        handleData: (dto, sink) {
          try {
            sink.add(Right(ChartMappers.live(dto)));
          } on Object catch (e) {
            sink.add(Left(UnexpectedFailure('bad live event: $e')));
          }
        },
        handleError: (e, _, sink) => sink.add(Left(failureFromError(e))),
      ),
    );
  }

  @override
  Future<Either<Failure, LastChart>> lastChart() async {
    try {
      return Right(ChartMappers.lastChart(await _source.lastChart()));
    } on Object catch (e) {
      return Left(failureFromError(e));
    }
  }

  @override
  Future<Either<Failure, Unit>> saveLastChart(
    InstrumentId id,
    Timeframe timeframe,
  ) async {
    try {
      await _source.setLastChart(instrument: id.key, timeframe: timeframe.code);
      return const Right(unit);
    } on Object catch (e) {
      return Left(failureFromError(e));
    }
  }
}
