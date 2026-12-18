import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import 'package:sandchart_mobile/core/error/failures.dart';
import 'package:sandchart_mobile/core/usecase/usecase.dart';
import 'package:sandchart_mobile/features/chart/domain/entities/candle_page.dart';
import 'package:sandchart_mobile/features/chart/domain/entities/timeframe.dart';
import 'package:sandchart_mobile/features/replay/domain/entities/replay_command.dart';
import 'package:sandchart_mobile/features/replay/domain/entities/replay_snapshot.dart';
import 'package:sandchart_mobile/features/replay/domain/repositories/replay_repository.dart';
import 'package:sandchart_mobile/features/replay/domain/usecases/replay_file_usecases.dart';
import 'package:sandchart_mobile/features/replay/domain/usecases/replay_params.dart';
import 'package:sandchart_mobile/features/replay/domain/usecases/replay_session_usecases.dart';
import 'package:sandchart_mobile/features/replay/domain/usecases/replay_trading_usecases.dart';

import '../helpers.dart';

class _MockRepository extends Mock implements ReplayRepository;

void main() {
  late _MockRepository repo;
  final snap = snapshot();

  setUpAll(() {
    registerFallbackValue(const ClosePosition());
    registerFallbackValue(btc);
    registerFallbackValue(Timeframe.h1);
  });
  setUp(() => repo = _MockRepository());

  test('LoadStartCandles asks for the page before a time', () async {
    final page = CandlePage(
      instrument: btcInstrument,
      candles: [bar(0)],
      atHistoryStart: true,
    );
    when(() => repo.loadStartCandles(btc, Timeframe.h1, before: 9))
        .thenAnswer((_) async => Right(page));
    final r = await LoadStartCandles(repo)(
      const StartCandlesParams(btc, Timeframe.h1, before: 9),
    );
    expect(r, Right<Failure, CandlePage>(page));
  });

  group('StartReplay', () {
    test('at a bar starts exactly there', () async {
      when(() => repo.start(btc, Timeframe.h1, t0))
          .thenAnswer((_) async => Right(snap));
      final r = await StartReplay(repo)(
        const StartReplayParams.atBar(btc, Timeframe.h1, t0),
      );
      expect(r, Right<Failure, ReplaySnapshot>(snap));
      verifyNever(() => repo.startNear(any(), any(), any()));
    });

    test('near a time asks the engine to find the bar', () async {
      when(() => repo.startNear(btc, Timeframe.h4, t0))
          .thenAnswer((_) async => Right(snap));
      await StartReplay(repo)(
        const StartReplayParams.near(btc, Timeframe.h4, t0),
      );
      verify(() => repo.startNear(btc, Timeframe.h4, t0)).called(1);
    });
  });

  group('StepReplay', () {
    test('passes the bar count', () async {
      when(() => repo.step(3)).thenAnswer((_) async => const Right(42));
      expect(await StepReplay(repo)(3), const Right<Failure, int>(42));
    });

    test('refuses zero bars without the engine', () async {
      final r = await StepReplay(repo)(0);
      expect(r.isLeft(), isTrue);
      verifyNever(() => repo.step(any()));
    });
  });

  test('StepReplayUntilExit clamps to the engine limit', () async {
    const out = ReplayStepResult(
      cut: 1,
      bars: 2,
      stopped: ReplayStopped.tradeClosed,
    );
    when(() => repo.stepUntilExit(any()))
        .thenAnswer((_) async => const Right(out));
    await StepReplayUntilExit(repo)(99999);
    await StepReplayUntilExit(repo)(0);
    verify(() => repo.stepUntilExit(5000)).called(1);
    verify(() => repo.stepUntilExit(1)).called(1);
  });

  test('LoadReplayState passes the cursors', () async {
    when(() => repo.state(Timeframe.h4, cursor: 7, tradesFrom: 2))
        .thenAnswer((_) async => Right(snap));
    await LoadReplayState(repo)(
      const ReplayStateParams(Timeframe.h4, cursor: 7, tradesFrom: 2),
    );
    verify(() => repo.state(Timeframe.h4, cursor: 7, tradesFrom: 2)).called(1);
  });

  test('SendReplayCommand gives the command at the cut', () async {
    when(() => repo.command(any(), any()))
        .thenAnswer((_) async => const Right(unit));
    const cmd = CancelOrder(3);
    await SendReplayCommand(repo)(const ReplayCommandParams(99, cmd));
    verify(() => repo.command(99, cmd)).called(1);
  });

  test('SetReplayAccount passes balance and fee', () async {
    when(() => repo.setAccount(balance: 5, feePpm: 6))
        .thenAnswer((_) async => const Right(unit));
    await SetReplayAccount(repo)(
      const ReplayAccountParams(balance: 5, feePpm: 6),
    );
    verify(() => repo.setAccount(balance: 5, feePpm: 6)).called(1);
  });

  test('ExportReplay and ExitReplay call through', () async {
    const file = ReplayFileData(name: 'a.replay', bytes: [1]);
    when(() => repo.export()).thenAnswer((_) async => const Right(file));
    when(() => repo.exit()).thenAnswer((_) async => const Right(unit));
    expect(
      await ExportReplay(repo)(const NoParams()),
      const Right<Failure, ReplayFileData>(file),
    );
    await ExitReplay(repo)(const NoParams());
    verify(() => repo.exit()).called(1);
  });

  group('OpenReplayFile', () {
    test('opens the bytes', () async {
      when(() => repo.open([1, 2])).thenAnswer((_) async => Right(snap));
      expect(
        await OpenReplayFile(repo)([1, 2]),
        Right<Failure, ReplaySnapshot>(snap),
      );
    });

    test('refuses a file above 32 MiB before the engine', () async {
      final r = await OpenReplayFile(repo)(
        List.filled(OpenReplayFile.maxBytes + 1, 0),
      );
      expect(r.getLeft().toNullable(), isA<InvalidInputFailure>());
      verifyNever(() => repo.open(any()));
    });
  });

  group('ShareReplay', () {
    const file = ReplayFileData(name: 'a.replay', bytes: [1]);

    test('exports, then shares with the origin', () async {
      when(() => repo.export()).thenAnswer((_) async => const Right(file));
      when(() => repo.shareFile(file, origin: (1, 2, 3, 4)))
          .thenAnswer((_) async => const Right(true));
      expect(
        await ShareReplay(repo)(const ShareReplayParams(origin: (1, 2, 3, 4))),
        const Right<Failure, bool>(true),
      );
    });

    test('a failed export shares nothing', () async {
      when(() => repo.export())
          .thenAnswer((_) async => const Left(UnexpectedFailure('no session')));
      final r = await ShareReplay(repo)(const ShareReplayParams());
      expect(r.getLeft().toNullable(), isA<UnexpectedFailure>());
      verifyNever(() => repo.shareFile(file));
    });
  });

  test('PickReplayFile calls through', () async {
    when(() => repo.pickFile()).thenAnswer((_) async => const Right([7]));
    final r = await PickReplayFile(repo)(const NoParams());
    expect(r.getRight().toNullable(), [7]);
  });
}
