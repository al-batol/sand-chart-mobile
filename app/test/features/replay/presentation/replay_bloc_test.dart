import 'dart:math';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';

import 'package:sandchart_mobile/core/error/failures.dart';
import 'package:sandchart_mobile/features/chart/domain/entities/candle_page.dart';
import 'package:sandchart_mobile/features/chart/domain/entities/instrument.dart';
import 'package:sandchart_mobile/features/chart/domain/entities/timeframe.dart';
import 'package:sandchart_mobile/features/replay/domain/entities/replay_command.dart';
import 'package:sandchart_mobile/features/replay/domain/entities/replay_snapshot.dart';
import 'package:sandchart_mobile/features/replay/domain/entities/replay_trading.dart';
import 'package:sandchart_mobile/features/replay/domain/repositories/replay_repository.dart';
import 'package:sandchart_mobile/features/replay/domain/usecases/replay_file_usecases.dart';
import 'package:sandchart_mobile/features/replay/domain/usecases/replay_session_usecases.dart';
import 'package:sandchart_mobile/features/replay/domain/usecases/replay_trading_usecases.dart';
import 'package:sandchart_mobile/features/replay/presentation/bloc/replay_bloc.dart';

import '../helpers.dart';

/// A scripted engine: [total] 1h bars, [revealed] of them shown.
class _FakeRepository implements ReplayRepository {
  int total = 10;
  int revealed = 2;
  int pickerBars = 300;
  bool isOpen = false;
  List<ReplayTrade> trades = const [];
  ReplayPosition? position;
  List<ReplayCancelled> cancelled = const [];
  Failure? failNext;
  final List<(int, ReplayCommand)> commands = [];
  final List<(int, int)> stateCalls = [];
  final List<Object> starts = [];
  int exits = 0;

  Either<Failure, T> _or<T>(T value) {
    final f = failNext;
    failNext = null;
    return f == null ? Right(value) : Left(f);
  }

  ReplaySnapshot _snap({int cursor = 0, int tradesFrom = 0}) {
    final current = revealed - 1;
    final from = min(cursor, revealed);
    final closed = trades.where((t) => t.exit.isClosed).length;
    final tf = min(tradesFrom, closed);
    return snapshot(
      current: current,
      from: from,
      trades: trades.sublist(tf),
      tradesFrom: tf,
      position: position,
      cancelled: cancelled,
      atEnd: revealed >= total,
    );
  }

  @override
  Future<Either<Failure, CandlePage>> loadStartCandles(
    InstrumentId id,
    Timeframe timeframe, {
    int? before,
  }) async => _or(
    CandlePage(
      instrument: btcInstrument,
      candles: before == null
          ? [for (var i = 0; i < pickerBars; i++) bar(1000 + i)]
          : [bar(998), bar(999)],
      atHistoryStart: before != null,
    ),
  );

  @override
  Future<Either<Failure, ReplaySnapshot>> start(
    InstrumentId id,
    Timeframe base,
    int startTime,
  ) async {
    starts.add(('at', startTime));
    isOpen = true;
    return _or(_snap());
  }

  @override
  Future<Either<Failure, ReplaySnapshot>> startNear(
    InstrumentId id,
    Timeframe base,
    int time,
  ) async {
    starts.add(('near', time));
    isOpen = true;
    return _or(_snap());
  }

  @override
  Future<Either<Failure, int>> step(int bars) async {
    final r = _or(0);
    if (r.isLeft()) return r;
    revealed = min(total, revealed + bars);
    return Right(t0 + revealed * hourMs);
  }

  @override
  Future<Either<Failure, ReplayStepResult>> stepUntilExit(int maxBars) async {
    revealed = min(total, revealed + 3);
    trades = const [closedTrade];
    position = null;
    return _or(
      const ReplayStepResult(
        cut: t0,
        bars: 3,
        stopped: ReplayStopped.tradeClosed,
      ),
    );
  }

  @override
  Future<Either<Failure, ReplaySnapshot>> state(
    Timeframe timeframe, {
    int cursor = 0,
    int tradesFrom = 0,
  }) async {
    stateCalls.add((cursor, tradesFrom));
    return _or(_snap(cursor: cursor, tradesFrom: tradesFrom));
  }

  @override
  Future<Either<Failure, Unit>> command(int cut, ReplayCommand command) async {
    final r = _or(unit);
    if (r.isRight()) commands.add((cut, command));
    return r;
  }

  @override
  Future<Either<Failure, Unit>> setAccount({
    required int balance,
    required int feePpm,
  }) async => _or(unit);

  @override
  Future<Either<Failure, ReplayFileData>> export() async =>
      _or(const ReplayFileData(name: 'BTCUSDT-1h.replay', bytes: [1]));

  @override
  Future<Either<Failure, ReplaySnapshot>> open(List<int> bytes) async {
    final r = _or(_snap());
    if (r.isRight()) isOpen = true;
    return r;
  }

  List<int>? picked = const [1, 2];
  bool shareResult = true;
  final List<(String, (double, double, double, double)?)> shares = [];

  @override
  Future<Either<Failure, List<int>?>> pickFile() async => _or(picked);

  @override
  Future<Either<Failure, bool>> shareFile(
    ReplayFileData file, {
    (double, double, double, double)? origin,
  }) async {
    shares.add((file.name, origin));
    return _or(shareResult);
  }

  @override
  Future<Either<Failure, Unit>> exit() async {
    exits++;
    isOpen = false;
    return const Right(unit);
  }
}

void main() {
  late _FakeRepository repo;

  ReplayBloc build({Random? random}) => ReplayBloc(
    LoadStartCandles(repo),
    StartReplay(repo),
    StepReplay(repo),
    StepReplayUntilExit(repo),
    LoadReplayState(repo),
    SendReplayCommand(repo),
    SetReplayAccount(repo),
    ShareReplay(repo),
    PickReplayFile(repo),
    OpenReplayFile(repo),
    ExitReplay(repo),
    random: random,
    interval: (_) => const Duration(milliseconds: 5),
  );

  setUp(() => repo = _FakeRepository());

  Future<ReplayBloc> running() async {
    final bloc = build()..add(const ReplayOpened(btc, Timeframe.h1));
    await bloc.stream.firstWhere((s) => s.status == ReplayStatus.picking);
    bloc.add(const ReplayStartedAtBar(t0));
    await bloc.stream.firstWhere((s) => s.status == ReplayStatus.ready);
    return bloc;
  }

  group('picking a start', () {
    blocTest<ReplayBloc, ReplayState>(
      'opening shows the pair bars to pick from',
      build: build,
      act: (b) => b.add(const ReplayOpened(btc, Timeframe.h1)),
      verify: (b) {
        expect(b.state.status, ReplayStatus.picking);
        expect(b.state.bars, hasLength(300));
        expect(b.state.instrument, btcInstrument);
        expect(b.state.session, isNull);
      },
    );

    blocTest<ReplayBloc, ReplayState>(
      'a failed load is shown',
      build: build,
      setUp: () => repo.failNext = const ProviderFailure('down'),
      act: (b) => b.add(const ReplayOpened(btc, Timeframe.h1)),
      verify: (b) {
        expect(b.state.status, ReplayStatus.failure);
        expect(b.state.failure, const ProviderFailure('down'));
      },
    );

    blocTest<ReplayBloc, ReplayState>(
      'older bars go in front, then history ends',
      build: build,
      act: (b) => b
        ..add(const ReplayOpened(btc, Timeframe.h1))
        ..add(const ReplayOlderStartBarsRequested()),
      verify: (b) {
        expect(b.state.bars.first, bar(998));
        expect(b.state.bars, hasLength(302));
        expect(b.state.atHistoryStart, isTrue);
      },
    );

    blocTest<ReplayBloc, ReplayState>(
      'a bar starts the session with every revealed bar',
      build: build,
      act: (b) => b
        ..add(const ReplayOpened(btc, Timeframe.h1))
        ..add(const ReplayStartedAtBar(t0 + hourMs)),
      verify: (b) {
        expect(repo.starts, [('at', t0 + hourMs)]);
        expect(b.state.status, ReplayStatus.ready);
        expect(b.state.bars, [bar(0), bar(1)]);
        expect(b.state.canStep, isTrue);
        expect(b.state.unsaved, isFalse);
      },
    );

    blocTest<ReplayBloc, ReplayState>(
      'a date starts near it',
      build: build,
      act: (b) => b
        ..add(const ReplayOpened(btc, Timeframe.h1))
        ..add(const ReplayStartedNear(12345)),
      verify: (_) => expect(repo.starts, [('near', 12345)]),
    );

    blocTest<ReplayBloc, ReplayState>(
      'random picks a bar with 100 bars of room after it',
      build: () => build(random: Random(1)),
      act: (b) => b
        ..add(const ReplayOpened(btc, Timeframe.h1))
        ..add(const ReplayStartedAtRandom()),
      verify: (_) {
        final (kind, time) = repo.starts.single as (String, int);
        expect(kind, 'at');
        final i = (time - t0) ~/ hourMs - 1000;
        expect(i, inInclusiveRange(0, 199));
      },
    );

    blocTest<ReplayBloc, ReplayState>(
      'random with few bars starts near a time before them',
      build: build,
      setUp: () => repo.pickerBars = 5,
      act: (b) => b
        ..add(const ReplayOpened(btc, Timeframe.h1))
        ..add(const ReplayStartedAtRandom()),
      verify: (_) {
        final (kind, time) = repo.starts.single as (String, int);
        expect(kind, 'near');
        expect(time, lessThan(bar(1004).openTime));
      },
    );

    blocTest<ReplayBloc, ReplayState>(
      'a refused start stays on the picker with the message',
      build: build,
      act: (b) async {
        b.add(const ReplayOpened(btc, Timeframe.h1));
        await Future<void>.delayed(Duration.zero);
        repo.failNext = const InvalidInputFailure('no cached bar');
        b.add(const ReplayStartedAtBar(1));
      },
      verify: (b) {
        expect(b.state.status, ReplayStatus.picking);
        expect(b.state.failure, const InvalidInputFailure('no cached bar'));
      },
    );
  });

  group('stepping', () {
    test('a step asks only for the bars from the last one shown', () async {
      final bloc = await running();
      bloc.add(const ReplayStepped());
      await bloc.stream.firstWhere((s) => s.bars.length == 3);
      expect(repo.stateCalls.last, (1, 0));
      expect(bloc.state.bars, [bar(0), bar(1), bar(2)]);
      expect(bloc.state.unsaved, isTrue);
      await bloc.close();
      expect(repo.exits, 1, reason: 'closing the route ends the session');
    });

    test('closed trades are kept and only later ones read', () async {
      repo.trades = const [closedTrade, openTrade];
      final bloc = await running();
      expect(bloc.state.trades, [closedTrade, openTrade]);
      expect(bloc.state.openTrade, openTrade);
      bloc.add(const ReplayStepped());
      await bloc.stream.firstWhere((s) => !s.busy && s.bars.length == 3);
      expect(repo.stateCalls.last, (1, 1));
      expect(bloc.state.trades, [closedTrade, openTrade]);
      await bloc.close();
    });

    test('skipping to the exit reveals until the trade closes', () async {
      repo.trades = const [openTrade];
      final bloc = await running();
      bloc.add(const ReplaySkippedToExit());
      await bloc.stream.firstWhere((s) => s.bars.length == 5);
      expect(bloc.state.trades, [closedTrade]);
      expect(bloc.state.openTrade, isNull);
      await bloc.close();
    });

    test('a refused step shows the message and keeps the bars', () async {
      final bloc = await running();
      repo.failNext = const InvalidInputFailure('caught up');
      bloc.add(const ReplayStepped());
      await bloc.stream.firstWhere((s) => s.failure != null);
      expect(bloc.state.bars, hasLength(2));
      expect(bloc.state.busy, isFalse);
      final id = bloc.state.noticeId;
      bloc.add(const ReplayNoticeDismissed());
      await bloc.stream.firstWhere((s) => s.failure == null);
      expect(bloc.state.noticeId, id);
      await bloc.close();
    });

    test('nothing steps at the end', () async {
      repo.total = 2;
      final bloc = await running();
      expect(bloc.state.canStep, isFalse);
      bloc.add(const ReplayStepped());
      await Future<void>.delayed(const Duration(milliseconds: 10));
      expect(repo.stateCalls, isEmpty);
      await bloc.close();
    });
  });

  group('play', () {
    test('steps by itself until the end, then stops', () async {
      repo.total = 6;
      final bloc = await running();
      bloc.add(const ReplayPlayToggled());
      final end = await bloc.stream.firstWhere(
        (s) => s.session!.atEnd && !s.playing,
      );
      expect(end.bars, hasLength(6));
      await bloc.close();
    });

    test('pausing stops the ticks', () async {
      repo.total = 1000;
      final bloc = await running();
      bloc
        ..add(const ReplayPlayToggled())
        ..add(const ReplayPaused());
      await Future<void>.delayed(const Duration(milliseconds: 40));
      final shown = repo.revealed;
      await Future<void>.delayed(const Duration(milliseconds: 40));
      expect(repo.revealed, shown);
      expect(bloc.state.playing, isFalse);
      await bloc.close();
    });

    test('an error stops playing', () async {
      repo.total = 1000;
      final bloc = await running();
      bloc.add(const ReplayPlayToggled());
      await bloc.stream.firstWhere((s) => s.bars.length >= 4);
      repo.failNext = const StorageFailure('disk');
      final s = await bloc.stream.firstWhere((s) => s.failure != null);
      expect(s.playing, isFalse);
      await bloc.close();
    });

    test('a manual step pauses play', () async {
      repo.total = 1000;
      final bloc = await running();
      bloc
        ..add(const ReplayPlayToggled())
        ..add(const ReplayStepped());
      await bloc.stream.firstWhere((s) => !s.playing && !s.busy);
      expect(bloc.state.playing, isFalse);
      await bloc.close();
    });

    blocTest<ReplayBloc, ReplayState>(
      'speed takes only offered values',
      build: build,
      act: (b) => b
        ..add(const ReplaySpeedChanged(5))
        ..add(const ReplaySpeedChanged(7)),
      verify: (b) => expect(b.state.speed, 5),
    );
  });

  group('trading', () {
    test('a command carries the cut on screen and refreshes', () async {
      final bloc = await running();
      final cut = bloc.state.session!.cut;
      repo.position = const ReplayPosition(
        side: TradeSide.long,
        qty: 10,
        avgEntry: 100,
        stop: 90,
        risk: 100,
        unrealized: 0,
      );
      const order = PlaceOrder(
        side: OrderSide.buy,
        type: OrderType.market,
        qty: 10,
        stop: 90,
      );
      bloc.add(const ReplayCommandSent(order));
      await bloc.stream.firstWhere((s) => s.session?.position != null);
      expect(repo.commands, [(cut, order)]);
      expect(bloc.state.unsaved, isTrue);
      await bloc.close();
    });

    test('orders the session cancelled by itself become a notice', () async {
      final bloc = await running();
      repo.cancelled = const [
        ReplayCancelled(id: 4, time: t0, reason: CancelReason.positionClosed),
      ];
      bloc.add(const ReplayStepped());
      final s = await bloc.stream.firstWhere(
        (s) => s.newlyCancelled.isNotEmpty,
      );
      expect(s.newlyCancelled.single.id, 4);
      // The same cancel is not new at the next step.
      bloc
        ..add(const ReplayNoticeDismissed())
        ..add(const ReplayStepped());
      await bloc.stream.firstWhere((s) => s.bars.length == 4);
      expect(bloc.state.newlyCancelled, isEmpty);
      await bloc.close();
    });

    test('a refused command keeps the session', () async {
      final bloc = await running();
      repo.failNext = const InvalidInputFailure('not enough funds');
      bloc.add(const ReplayCommandSent(ClosePosition()));
      final s = await bloc.stream.firstWhere((s) => s.failure != null);
      expect(s.failure!.message, 'not enough funds');
      expect(repo.commands, isEmpty);
      await bloc.close();
    });

    test('the account is sent before the first order only', () async {
      final bloc = await running();
      bloc.add(const ReplayAccountChanged(balance: 5, feePpm: 0));
      await bloc.stream.firstWhere(
        (s) => !s.busy && repo.stateCalls.isNotEmpty,
      );
      expect(repo.stateCalls, hasLength(1));
      await bloc.close();
    });
  });

  group('files', () {
    test('sharing hands the file over and marks it saved', () async {
      final bloc = await running();
      bloc.add(const ReplayStepped());
      await bloc.stream.firstWhere((s) => s.unsaved);
      bloc.add(const ReplayShareRequested(origin: (1, 2, 3, 4)));
      final done = await bloc.stream.firstWhere((s) => !s.unsaved);
      expect(done.filing, isFalse);
      expect(repo.shares, [('BTCUSDT-1h.replay', (1.0, 2.0, 3.0, 4.0))]);
      await bloc.close();
    });

    test('a dismissed share sheet keeps the session unsaved', () async {
      final bloc = await running();
      repo.shareResult = false;
      bloc.add(const ReplayStepped());
      await bloc.stream.firstWhere((s) => s.unsaved);
      bloc.add(const ReplayShareRequested());
      await bloc.stream.firstWhere((s) => s.filing);
      final s = await bloc.stream.firstWhere((s) => !s.filing);
      expect(s.unsaved, isTrue);
      expect(repo.shares, hasLength(1));
      await bloc.close();
    });

    blocTest<ReplayBloc, ReplayState>(
      'a picked file opens as the session',
      build: build,
      act: (b) => b.add(const ReplayOpenFileRequested()),
      verify: (b) {
        expect(b.state.status, ReplayStatus.ready);
        expect(b.state.filing, isFalse);
        // Opened, then exited when the bloc closed.
        expect(repo.exits, 1);
      },
    );

    blocTest<ReplayBloc, ReplayState>(
      'a cancelled pick changes nothing',
      build: build,
      setUp: () => repo.picked = null,
      act: (b) => b.add(const ReplayOpenFileRequested()),
      verify: (b) {
        expect(b.state.status, ReplayStatus.initial);
        expect(b.state.failure, isNull);
        expect(repo.isOpen, isFalse);
      },
    );

    blocTest<ReplayBloc, ReplayState>(
      'a failed pick shows a notice',
      build: build,
      setUp: () => repo.failNext = const InvalidInputFailure('too big'),
      act: (b) => b.add(const ReplayOpenFileRequested()),
      verify: (b) {
        expect(b.state.failure, isA<InvalidInputFailure>());
        expect(repo.isOpen, isFalse);
      },
    );

    blocTest<ReplayBloc, ReplayState>(
      'a file opens as the session, also without picking',
      build: build,
      act: (b) => b.add(const ReplayFileOpened([1, 2])),
      verify: (b) {
        expect(b.state.status, ReplayStatus.ready);
        expect(b.state.id, btc);
        expect(b.state.unsaved, isFalse);
      },
    );

    test('a refused file leaves the running session', () async {
      final bloc = await running();
      repo.failNext = const InvalidInputFailure('damaged');
      bloc.add(const ReplayFileOpened([0]));
      final s = await bloc.stream.firstWhere((s) => s.failure != null);
      expect(s.status, ReplayStatus.ready);
      expect(s.bars, hasLength(2));
      await bloc.close();
    });
  });

  test('restart ends the session and picks again', () async {
    final bloc = await running();
    bloc.add(const ReplayRestarted());
    await bloc.stream.firstWhere((s) => s.status == ReplayStatus.picking);
    expect(repo.exits, 1);
    expect(bloc.state.session, isNull);
    await bloc.close();
    expect(repo.exits, 1, reason: 'no session is left to end');
  });

  test('another timeframe reloads the whole series', () async {
    final bloc = await running();
    final series = bloc.state.seriesId;
    bloc.add(const ReplayTimeframeChanged(Timeframe.h4));
    await bloc.stream.firstWhere((s) => s.seriesId != series);
    expect(repo.stateCalls.last, (0, 0));
    await bloc.close();
  });
}
