import 'dart:async';
import 'dart:math';

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

import 'package:sandchart_mobile/core/error/failures.dart';
import 'package:sandchart_mobile/core/usecase/usecase.dart';
import 'package:sandchart_mobile/features/chart/domain/entities/candle.dart';
import 'package:sandchart_mobile/features/chart/domain/entities/candle_page.dart';
import 'package:sandchart_mobile/features/chart/domain/entities/instrument.dart';
import 'package:sandchart_mobile/features/chart/domain/entities/timeframe.dart';
import 'package:sandchart_mobile/features/replay/domain/entities/replay_command.dart';
import 'package:sandchart_mobile/features/replay/domain/entities/replay_snapshot.dart';
import 'package:sandchart_mobile/features/replay/domain/entities/replay_trading.dart';
import 'package:sandchart_mobile/features/replay/domain/usecases/replay_file_usecases.dart';
import 'package:sandchart_mobile/features/replay/domain/usecases/replay_params.dart';
import 'package:sandchart_mobile/features/replay/domain/usecases/replay_session_usecases.dart';
import 'package:sandchart_mobile/features/replay/domain/usecases/replay_trading_usecases.dart';

part 'replay_bloc.freezed.dart';
part 'replay_event.dart';
part 'replay_state.dart';

/// The replay route: picks a start, then runs the engine's replay session.
///
/// Every event runs one after another (sequential), so a step, a command and
/// a play tick never overlap and each command carries the cut on screen.
/// After each change it asks the engine only for the bars and trades it does
/// not have yet. Play steps one bar per tick at [ReplayState.speed] bars per
/// second until paused, at the end, or on an error.
@injectable
class ReplayBloc extends Bloc<ReplayEvent, ReplayState> {
  ReplayBloc(
    this._loadStartCandles,
    this._start,
    this._step,
    this._stepUntilExit,
    this._loadState,
    this._send,
    this._setAccount,
    this._share,
    this._pick,
    this._open,
    this._exit, {
    @ignoreParam Random? random,
    @ignoreParam Duration Function(int speed)? interval,
  }) : _random = random ?? Random(),
       _interval = interval ?? _defaultInterval,
       super(const ReplayState()) {
    on<ReplayEvent>(_onEvent, transformer: sequential());
  }

  final LoadStartCandles _loadStartCandles;
  final StartReplay _start;
  final StepReplay _step;
  final StepReplayUntilExit _stepUntilExit;
  final LoadReplayState _loadState;
  final SendReplayCommand _send;
  final SetReplayAccount _setAccount;
  final ShareReplay _share;
  final PickReplayFile _pick;
  final OpenReplayFile _open;
  final ExitReplay _exit;
  final Random _random;
  final Duration Function(int speed) _interval;

  /// A random start leaves at least this many bars after it to trade.
  static const int randomRoom = 100;

  /// Most bars one "skip to exit" reveals.
  static const int skipMaxBars = 5000;

  static Duration _defaultInterval(int speed) =>
      Duration(milliseconds: 1000 ~/ speed);

  Timer? _timer;

  /// Bumped by every play and pause, so a tick of an older run does nothing.
  int _run = 0;

  Future<void> _onEvent(ReplayEvent event, Emitter<ReplayState> emit) async {
    switch (event) {
      case ReplayOpened(:final id, :final timeframe):
        await _openPicker(id, timeframe, emit);
      case ReplayOlderStartBarsRequested():
        await _older(emit);
      case ReplayStartedAtBar(:final time):
        await _startWith(emit, StartReplayParams.atBar, time);
      case ReplayStartedNear(:final time):
        await _startWith(emit, StartReplayParams.near, time);
      case ReplayStartedAtRandom():
        await _startRandom(emit);
      case ReplayFileOpened(:final bytes):
        await _openFile(bytes, emit);
      case ReplayStepped(:final bars):
        _stopPlaying(emit);
        if (state.canStep) await _advance(emit, () => _step(bars));
      case ReplaySkippedToExit():
        _stopPlaying(emit);
        if (state.canStep) {
          await _advance(emit, () => _stepUntilExit(skipMaxBars));
        }
      case ReplayPlayToggled():
        if (state.playing) {
          _stopPlaying(emit);
        } else if (state.canStep) {
          emit(state.copyWith(playing: true));
          _schedule(++_run, immediately: true);
        }
      case ReplayPaused():
        _stopPlaying(emit);
      case ReplaySpeedChanged(:final speed):
        if (replaySpeeds.contains(speed)) emit(state.copyWith(speed: speed));
      case _ReplayTicked(:final run):
        await _tick(run, emit);
      case ReplayTimeframeChanged(:final timeframe):
        await _changeTimeframe(timeframe, emit);
      case ReplayCommandSent(:final command):
        await _command(command, emit);
      case ReplayAccountChanged(:final balance, :final feePpm):
        await _account(balance, feePpm, emit);
      case ReplayShareRequested(:final origin):
        await _shareFile(origin, emit);
      case ReplayOpenFileRequested():
        await _pickFile(emit);
      case ReplayRestarted():
        await _restart(emit);
      case ReplayNoticeDismissed():
        emit(state.copyWith(failure: null, newlyCancelled: const []));
    }
  }

  // ---- Picking a start ---------------------------------------------------

  Future<void> _openPicker(
    InstrumentId id,
    Timeframe timeframe,
    Emitter<ReplayState> emit,
  ) async {
    _stopPlaying(emit);
    emit(
      ReplayState(
        status: ReplayStatus.loadingStart,
        id: id,
        timeframe: timeframe,
        speed: state.speed,
        seriesId: state.seriesId + 1,
      ),
    );
    final result = await _loadStartCandles(StartCandlesParams(id, timeframe));
    switch (result) {
      case Left(value: final failure):
        emit(state.copyWith(status: ReplayStatus.failure, failure: failure));
      case Right(value: final page):
        _showPicker(page, emit);
    }
  }

  void _showPicker(CandlePage page, Emitter<ReplayState> emit) => emit(
    state.copyWith(
      status: ReplayStatus.picking,
      instrument: page.instrument,
      bars: page.candles,
      seriesId: state.seriesId + 1,
      atHistoryStart: page.atHistoryStart,
    ),
  );

  Future<void> _older(Emitter<ReplayState> emit) async {
    final id = state.id;
    if (id == null ||
        state.status != ReplayStatus.picking ||
        state.atHistoryStart ||
        state.bars.isEmpty) {
      return;
    }
    final before = state.bars.first.openTime;
    emit(state.copyWith(loadingOlder: true));
    final result = await _loadStartCandles(
      StartCandlesParams(id, state.timeframe, before: before),
    );
    if (state.status != ReplayStatus.picking) return;
    emit(
      result.match((_) => state.copyWith(loadingOlder: false), (page) {
        final older = page.candles.where((c) => c.openTime < before);
        return state.copyWith(
          loadingOlder: false,
          bars: [...older, ...state.bars],
          atHistoryStart: page.atHistoryStart || older.isEmpty,
        );
      }),
    );
  }

  Future<void> _startWith(
    Emitter<ReplayState> emit,
    StartReplayParams Function(InstrumentId, Timeframe, int) params,
    int time,
  ) async {
    final id = state.id;
    if (id == null || state.status != ReplayStatus.picking) return;
    emit(state.copyWith(status: ReplayStatus.starting));
    final result = await _start(params(id, state.timeframe, time));
    _session(result, emit, unsaved: false);
  }

  /// A bar among the picker's, leaving [randomRoom] bars after it; with too
  /// few bars, a time in the last year and the engine finds the bar.
  Future<void> _startRandom(Emitter<ReplayState> emit) async {
    final bars = state.bars;
    if (bars.length > randomRoom + 1) {
      final i = _random.nextInt(bars.length - randomRoom);
      await _startWith(emit, StartReplayParams.atBar, bars[i].openTime);
      return;
    }
    final last = bars.isEmpty
        ? DateTime.now().millisecondsSinceEpoch
        : bars.last.openTime;
    final span = state.timeframe.approxMs * randomRoom * 3;
    await _startWith(
      emit,
      StartReplayParams.near,
      last - span - _random.nextInt(span),
    );
  }

  Future<void> _openFile(List<int> bytes, Emitter<ReplayState> emit) async {
    _stopPlaying(emit);
    final previous = state.status;
    emit(state.copyWith(status: ReplayStatus.starting));
    final result = await _open(bytes);
    if (result.isLeft() && previous != ReplayStatus.starting) {
      // A refused file leaves what was shown (the engine kept its session).
      emit(state.copyWith(status: previous));
    }
    _session(result, emit, unsaved: false);
  }

  /// Shows a whole new session, or the failure that kept it from opening.
  void _session(
    Either<Failure, ReplaySnapshot> result,
    Emitter<ReplayState> emit, {
    required bool unsaved,
  }) {
    switch (result) {
      case Left(value: final failure):
        emit(
          state.copyWith(
            status: state.status == ReplayStatus.starting
                ? ReplayStatus.picking
                : state.status,
            failure: failure,
            noticeId: state.noticeId + 1,
          ),
        );
      case Right(value: final s):
        emit(
          state.copyWith(
            status: ReplayStatus.ready,
            id: s.instrument.id,
            instrument: s.instrument,
            timeframe: s.timeframe,
            session: s,
            bars: s.bars,
            trades: s.trades,
            seriesId: state.seriesId + 1,
            atHistoryStart: true,
            loadingOlder: false,
            unsaved: unsaved,
            failure: null,
            newlyCancelled: const [],
          ),
        );
    }
  }

  // ---- Running the session -------------------------------------------------

  /// Runs a step, then reads what changed. False when it failed.
  Future<bool> _advance<T>(
    Emitter<ReplayState> emit,
    Future<Either<Failure, T>> Function() step,
  ) async {
    emit(state.copyWith(busy: true));
    final result = await step();
    if (result case Left(value: final failure)) {
      _fail(failure, emit);
      return false;
    }
    return await _refresh(emit);
  }

  /// Reads the bars from the last one shown (it may have been forming) and
  /// the trades after the closed ones, and merges them in.
  Future<bool> _refresh(
    Emitter<ReplayState> emit, {
    bool changed = true,
  }) async {
    final closed = state.trades.where((t) => t.exit.isClosed).length;
    final cursor = max(0, state.bars.length - 1);
    final result = await _loadState(
      ReplayStateParams(state.timeframe, cursor: cursor, tradesFrom: closed),
    );
    switch (result) {
      case Left(value: final failure):
        _fail(failure, emit);
        return false;
      case Right(value: final s):
        final before = state.session;
        final known = {
          for (final c in before?.cancelled ?? const <ReplayCancelled>[]) c.id,
        };
        final fresh = s.cancelled.where((c) => !known.contains(c.id)).toList();
        final reset = s.from > state.bars.length;
        emit(
          state.copyWith(
            session: s,
            bars: reset ? s.bars : [...state.bars.take(s.from), ...s.bars],
            seriesId: reset ? state.seriesId + 1 : state.seriesId,
            trades: [...state.trades.take(s.tradesFrom), ...s.trades],
            busy: false,
            unsaved: state.unsaved || changed,
            newlyCancelled: fresh.isEmpty ? state.newlyCancelled : fresh,
            noticeId: fresh.isEmpty ? state.noticeId : state.noticeId + 1,
          ),
        );
        if (!state.canStep) _stopPlaying(emit);
        return true;
    }
  }

  void _fail(Failure failure, Emitter<ReplayState> emit) {
    _cancelTimer();
    emit(
      state.copyWith(
        busy: false,
        playing: false,
        failure: failure,
        noticeId: state.noticeId + 1,
      ),
    );
  }

  Future<void> _tick(int run, Emitter<ReplayState> emit) async {
    if (run != _run || !state.playing) return;
    if (!state.canStep) {
      _stopPlaying(emit);
      return;
    }
    final ok = await _advance(emit, () => _step(1));
    if (ok && state.playing && run == _run) _schedule(run);
  }

  void _schedule(int run, {bool immediately = false}) {
    _cancelTimer();
    if (immediately) {
      add(_ReplayTicked(run));
      return;
    }
    _timer = Timer(_interval(state.speed), () {
      if (!isClosed) add(_ReplayTicked(run));
    });
  }

  void _stopPlaying(Emitter<ReplayState> emit) {
    _run++;
    _cancelTimer();
    if (state.playing) emit(state.copyWith(playing: false));
  }

  void _cancelTimer() {
    _timer?.cancel();
    _timer = null;
  }

  Future<void> _changeTimeframe(
    Timeframe timeframe,
    Emitter<ReplayState> emit,
  ) async {
    if (timeframe == state.timeframe) return;
    if (state.status == ReplayStatus.picking ||
        state.status == ReplayStatus.failure) {
      final id = state.id;
      if (id != null) await _openPicker(id, timeframe, emit);
      return;
    }
    if (state.status != ReplayStatus.ready) return;
    _stopPlaying(emit);
    final result = await _loadState(ReplayStateParams(timeframe));
    switch (result) {
      case Left(value: final failure):
        _fail(failure, emit);
      case Right(value: final s):
        emit(
          state.copyWith(
            timeframe: s.timeframe,
            session: s,
            bars: s.bars,
            trades: s.trades,
            seriesId: state.seriesId + 1,
          ),
        );
    }
  }

  Future<void> _command(
    ReplayCommand command,
    Emitter<ReplayState> emit,
  ) async {
    final session = state.session;
    if (!state.canTrade || session == null) return;
    _stopPlaying(emit);
    await _advance(
      emit,
      () => _send(ReplayCommandParams(session.cut, command)),
    );
  }

  Future<void> _account(
    int balance,
    int feePpm,
    Emitter<ReplayState> emit,
  ) async {
    if (!state.canTrade || state.session!.accountLocked) return;
    await _advance(
      emit,
      () => _setAccount(ReplayAccountParams(balance: balance, feePpm: feePpm)),
    );
  }

  Future<void> _shareFile(
    (double, double, double, double)? origin,
    Emitter<ReplayState> emit,
  ) async {
    if (state.session == null) return;
    _stopPlaying(emit);
    emit(state.copyWith(filing: true));
    final result = await _share(ShareReplayParams(origin: origin));
    emit(state.copyWith(filing: false));
    result.match(
      (failure) => _fail(failure, emit),
      // Shared: the session is kept outside the app, leaving drops nothing.
      (shared) => shared ? emit(state.copyWith(unsaved: false)) : null,
    );
  }

  Future<void> _pickFile(Emitter<ReplayState> emit) async {
    _stopPlaying(emit);
    emit(state.copyWith(filing: true));
    final result = await _pick(const NoParams());
    emit(state.copyWith(filing: false));
    switch (result) {
      case Left(value: final failure):
        _fail(failure, emit);
      case Right(value: final bytes?):
        await _openFile(bytes, emit);
      case Right(value: null):
        break; // cancelled
    }
  }

  Future<void> _restart(Emitter<ReplayState> emit) async {
    final id = state.id;
    _stopPlaying(emit);
    await _exit(const NoParams());
    if (id != null) await _openPicker(id, state.timeframe, emit);
  }

  /// Ends the engine's session with the route: the pair's live data flows
  /// again on the chart.
  @override
  Future<void> close() async {
    _run++;
    _cancelTimer();
    if (state.session != null) await _exit(const NoParams());
    await super.close();
  }
}
