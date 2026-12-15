part of 'chart_bloc.dart';

enum ChartStatus { initial, loading, ready, failure }

/// Where the live stream of the open chart stands.
enum LiveStatus { off, connecting, live, disconnected, paused }

@freezed
abstract class ChartState with _$ChartState {
  const factory ChartState({
    @Default(ChartStatus.initial) ChartStatus status,
    InstrumentId? id,
    @Default(Timeframe.fallback) Timeframe timeframe,
    Instrument? instrument,

    /// The view of the engine's candles, ascending by open time.
    @Default(<Candle>[]) List<Candle> candles,

    /// Bumped when [candles] were replaced as a whole (new chart, backfill
    /// reset), so the renderer resets instead of merging.
    @Default(0) int seriesId,
    @Default(false) bool atHistoryStart,
    @Default(false) bool loadingOlder,

    /// Bumped when an older page failed, so the renderer may ask again.
    @Default(0) int olderFailures,
    @Default(LiveStatus.off) LiveStatus live,

    /// The exchange failed and the cache is shown.
    String? warning,

    /// The pair's module is off: cache only, no live stream.
    String? moduleOff,
    Failure? failure,
  }) = _ChartState;
}
