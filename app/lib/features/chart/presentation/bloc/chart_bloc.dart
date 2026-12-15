import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

import 'package:sandchart_mobile/core/error/failures.dart';
import 'package:sandchart_mobile/features/chart/domain/entities/candle.dart';
import 'package:sandchart_mobile/features/chart/domain/entities/instrument.dart';
import 'package:sandchart_mobile/features/chart/domain/entities/live_update.dart';
import 'package:sandchart_mobile/features/chart/domain/entities/timeframe.dart';
import 'package:sandchart_mobile/features/chart/domain/usecases/chart_params.dart';
import 'package:sandchart_mobile/features/chart/domain/usecases/last_chart_usecases.dart';
import 'package:sandchart_mobile/features/chart/domain/usecases/load_candles.dart';
import 'package:sandchart_mobile/features/chart/domain/usecases/load_older_candles.dart';
import 'package:sandchart_mobile/features/chart/domain/usecases/watch_live_candles.dart';

part 'chart_bloc.freezed.dart';
part 'chart_event.dart';
part 'chart_state.dart';

/// The open chart: its candles as the engine has them, older pages on demand
/// and live updates while the app is in the foreground.
///
/// Session events are restartable: opening another pair or timeframe cancels
/// the running load and live stream. Older pages are droppable: one at a time.
@injectable
class ChartBloc extends Bloc<ChartEvent, ChartState> {
  ChartBloc(
    this._loadCandles,
    this._loadOlder,
    this._watchLive,
    this._saveLastChart,
  ) : super(const ChartState()) {
    on<ChartSessionEvent>(_onSession, transformer: restartable());
    on<ChartOlderRequested>(_onOlder, transformer: droppable());
  }

  final LoadCandles _loadCandles;
  final LoadOlderCandles _loadOlder;
  final WatchLiveCandles _watchLive;
  final SaveLastChart _saveLastChart;

  Future<void> _onSession(
    ChartSessionEvent event,
    Emitter<ChartState> emit,
  ) async {
    switch (event) {
      case ChartPaused():
        if (state.live != LiveStatus.off) {
          emit(state.copyWith(live: LiveStatus.paused));
        }
        return; // the restart already cancelled the live stream
      case ChartOpened(:final id, :final timeframe):
        if (!await _open(id, timeframe, emit)) return;
      case ChartRetried():
        final id = state.id;
        if (id == null || !await _open(id, state.timeframe, emit)) return;
      case ChartResumed():
        final id = state.id;
        if (id == null) return;
        if (state.status != ChartStatus.ready) {
          if (!await _open(id, state.timeframe, emit)) return;
        } else {
          await _backfill(id, emit);
        }
    }
    await _follow(emit);
  }

  /// Loads the newest page as a new series. False when it failed.
  Future<bool> _open(
    InstrumentId id,
    Timeframe timeframe,
    Emitter<ChartState> emit,
  ) async {
    emit(
      ChartState(
        status: ChartStatus.loading,
        id: id,
        timeframe: timeframe,
        seriesId: state.seriesId + 1,
      ),
    );
    final result = await _loadCandles(ChartParams(id, timeframe));
    switch (result) {
      case Left(value: final failure):
        emit(state.copyWith(status: ChartStatus.failure, failure: failure));
        return false;
      case Right(value: final page):
        emit(
          state.copyWith(
            status: ChartStatus.ready,
            instrument: page.instrument,
            candles: page.candles,
            seriesId: state.seriesId + 1,
            atHistoryStart: page.atHistoryStart,
            warning: page.warning,
            moduleOff: page.moduleOff,
          ),
        );
        // Remembering the chart is best effort; a failure changes nothing here.
        _saveLastChart(ChartParams(id, timeframe)).ignore();
        return true;
    }
  }

  /// After a pause: the newest page (the engine catches up over REST) merged
  /// into what is shown, keeping the older pages the user scrolled to.
  Future<void> _backfill(InstrumentId id, Emitter<ChartState> emit) async {
    final result = await _loadCandles(ChartParams(id, state.timeframe));
    result.match(
      (failure) => emit(state.copyWith(warning: failure.message)),
      (page) => emit(
        state.copyWith(
          candles: mergeCandles(state.candles, page.candles),
          warning: page.warning,
          moduleOff: page.moduleOff,
        ),
      ),
    );
  }

  Future<void> _follow(Emitter<ChartState> emit) async {
    final id = state.id;
    if (id == null || state.moduleOff != null) {
      emit(state.copyWith(live: LiveStatus.off));
      return;
    }
    emit(state.copyWith(live: LiveStatus.connecting));
    await emit.forEach(
      _watchLive(ChartParams(id, state.timeframe)),
      onData: (result) => result.match(
        (failure) =>
            state.copyWith(live: LiveStatus.off, warning: failure.message),
        _apply,
      ),
    );
  }

  ChartState _apply(LiveUpdate update) => switch (update) {
    LiveTick(:final live) => state.copyWith(
      candles: upsertCandle(state.candles, live.candle),
      live: LiveStatus.live,
    ),
    LiveBackfill(:final candles, reset: true) => state.copyWith(
      candles: candles,
      seriesId: state.seriesId + 1,
      atHistoryStart: false,
      live: LiveStatus.live,
    ),
    LiveBackfill(:final candles) => state.copyWith(
      candles: mergeCandles(state.candles, candles),
      live: LiveStatus.live,
    ),
    LiveDisconnected() => state.copyWith(live: LiveStatus.disconnected),
  };

  Future<void> _onOlder(
    ChartOlderRequested event,
    Emitter<ChartState> emit,
  ) async {
    final id = state.id;
    if (id == null ||
        state.status != ChartStatus.ready ||
        state.atHistoryStart ||
        state.candles.isEmpty) {
      return;
    }
    final seriesId = state.seriesId;
    final before = state.candles.first.openTime;
    emit(state.copyWith(loadingOlder: true));
    final result = await _loadOlder(
      OlderCandlesParams(id, state.timeframe, before: before),
    );
    if (state.seriesId != seriesId) return; // another chart opened meanwhile
    emit(
      result.match(
        (failure) => state.copyWith(
          loadingOlder: false,
          olderFailures: state.olderFailures + 1,
        ),
        (page) {
          final older = page.candles.where((c) => c.openTime < before);
          return state.copyWith(
            loadingOlder: false,
            candles: [...older, ...state.candles],
            atHistoryStart: page.atHistoryStart || older.isEmpty,
          );
        },
      ),
    );
  }
}

/// [candle] put in place: replaces the bar with the same open time, appends
/// a newer one, ignores one older than the series' last bar that is not in it.
List<Candle> upsertCandle(List<Candle> candles, Candle candle) {
  if (candles.isEmpty) return [candle];
  final last = candles.last;
  if (candle.openTime == last.openTime) {
    return [...candles.take(candles.length - 1), candle];
  }
  if (candle.openTime > last.openTime) return [...candles, candle];
  return mergeCandles(candles, [candle]);
}

/// Both series merged by open time, ascending; [newer] wins on equal times.
List<Candle> mergeCandles(List<Candle> current, List<Candle> newer) {
  if (newer.isEmpty) return current;
  if (current.isEmpty || newer.first.openTime > current.last.openTime) {
    return [...current, ...newer];
  }
  final byTime = <int, Candle>{for (final c in current) c.openTime: c};
  for (final c in newer) {
    byTime[c.openTime] = c;
  }
  final merged = byTime.values.toList()
    ..sort((a, b) => a.openTime.compareTo(b.openTime));
  return merged;
}
