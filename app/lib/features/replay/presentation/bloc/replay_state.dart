part of 'replay_bloc.dart';

enum ReplayStatus {
  initial,

  /// Bars of the pair are loading for the start picker.
  loadingStart,

  /// The start picker shows the pair's bars.
  picking,

  /// A start or a file is opening.
  starting,

  /// The session runs.
  ready,

  /// The picker's bars could not be loaded.
  failure,
}

/// Play speeds in bars per second, as desktop offers them.
const List<int> replaySpeeds = [1, 2, 3, 5, 10];

@freezed
abstract class ReplayState with _$ReplayState {
  const factory ReplayState({
    @Default(ReplayStatus.initial) ReplayStatus status,
    InstrumentId? id,

    /// The chart's timeframe: the picker's, then the session's view.
    @Default(Timeframe.fallback) Timeframe timeframe,
    Instrument? instrument,

    /// Picker: the pair's bars. Session: every revealed bar of [timeframe].
    @Default(<Candle>[]) List<Candle> bars,

    /// Bumped when [bars] were replaced as a whole, so the chart resets.
    @Default(0) int seriesId,
    @Default(false) bool atHistoryStart,
    @Default(false) bool loadingOlder,

    /// The session as the engine last reported it; `null` while picking.
    ReplaySnapshot? session,

    /// Every trade so far, closed ones first, the open one last.
    @Default(<ReplayTrade>[]) List<ReplayTrade> trades,
    @Default(false) bool playing,
    @Default(1) int speed,

    /// A step or command is running.
    @Default(false) bool busy,

    /// The session changed since it was opened, saved or shared.
    @Default(false) bool unsaved,

    /// The last refusal or error, shown once; bumped [noticeId] each time.
    Failure? failure,

    /// Orders the session cancelled by itself at the last step or command.
    @Default(<ReplayCancelled>[]) List<ReplayCancelled> newlyCancelled,
    @Default(0) int noticeId,

    /// A file to share, set by an export until handled.
    ReplayFileData? export,
  }) = _ReplayState;

  const ReplayState._();

  /// Steps and commands are taken: a session runs and has not caught up.
  bool get canTrade =>
      status == ReplayStatus.ready &&
      session != null &&
      !session!.finished &&
      !session!.caughtUp;

  bool get canStep => canTrade && !session!.atEnd;

  /// The trade still open at the cut, if any.
  ReplayTrade? get openTrade => switch (trades) {
    [..., final t] when !t.exit.isClosed => t,
    _ => null,
  };

  /// Close of the last revealed bar: where a market order fills.
  int? get lastClose => bars.isEmpty ? null : bars.last.close;
}
