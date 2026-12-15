import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sandchart_mobile/core/error/failures.dart';
import 'package:sandchart_mobile/features/chart/domain/entities/timeframe.dart';
import 'package:sandchart_mobile/features/drawings/domain/entities/drawing.dart';
import 'package:sandchart_mobile/features/drawings/domain/entities/position_result.dart';
import 'package:sandchart_mobile/features/drawings/domain/usecases/drawing_usecases.dart';
import 'package:sandchart_mobile/features/drawings/presentation/bloc/drawings_bloc.dart';

import '../fake_drawings_repository.dart';
import '../fixtures.dart';

void main() {
  late FakeDrawingsRepository repo;

  DrawingsBloc build() => DrawingsBloc(
    LoadDrawings(repo),
    ApplyDrawingStep(repo),
    LoadPositionOutcomes(repo),
  );

  Future<DrawingsBloc> opened() async {
    final bloc = build()..add(const DrawingsOpened(btc, Timeframe.h1, 2));
    await bloc.stream.firstWhere((s) => s.status == DrawingsStatus.ready);
    await pumpEventQueue();
    return bloc;
  }

  List<String> ids(DrawingsState s) => [for (final d in s.drawings) d.id];

  setUp(() => repo = FakeDrawingsRepository());

  blocTest<DrawingsBloc, DrawingsState>(
    'opening a pair loads what the engine stores',
    setUp: () => repo.store['a'] = hline('a'),
    build: build,
    act: (b) => b.add(const DrawingsOpened(btc, Timeframe.h4, 2)),
    expect: () => [
      isA<DrawingsState>()
          .having((s) => s.status, 'status', DrawingsStatus.loading)
          .having((s) => s.timeframe, 'timeframe', Timeframe.h4),
      isA<DrawingsState>()
          .having((s) => s.status, 'status', DrawingsStatus.ready)
          .having((s) => s.drawings, 'drawings', [hline('a')]),
    ],
  );

  test(
    'a committed step is shown, saved and can be undone and redone',
    () async {
      final bloc = await opened();
      bloc.add(DrawingsStepCommitted([DrawingEdit(after: hline('a'))]));
      await pumpEventQueue();
      expect(ids(bloc.state), ['a']);
      expect(repo.store.keys, ['a']);
      expect(bloc.state.canUndo, isTrue);
      final rev = bloc.state.revision;

      bloc.add(const DrawingsUndone());
      await pumpEventQueue();
      expect(ids(bloc.state), isEmpty);
      expect(repo.store, isEmpty);
      expect(bloc.state.canRedo, isTrue);
      expect(bloc.state.revision, rev + 1);

      bloc.add(const DrawingsRedone());
      await pumpEventQueue();
      expect(ids(bloc.state), ['a']);
      expect(repo.store.keys, ['a']);
      expect(bloc.state.canRedo, isFalse);
      await bloc.close();
    },
  );

  test('a new step clears redo', () async {
    final bloc = await opened();
    bloc
      ..add(DrawingsStepCommitted([DrawingEdit(after: hline('a'))]))
      ..add(const DrawingsUndone())
      ..add(DrawingsStepCommitted([DrawingEdit(after: hline('b'))]));
    await pumpEventQueue();
    expect(ids(bloc.state), ['b']);
    expect(bloc.state.canRedo, isFalse);
    expect(bloc.state.undo, hasLength(1));
    await bloc.close();
  });

  test('a failed save shows what is stored and drops the step', () async {
    repo.store['a'] = hline('a');
    final bloc = await opened();
    final rev = bloc.state.revision;
    repo.failNextSave = const StorageFailure('disk');
    bloc.add(
      DrawingsStepCommitted([
        DrawingEdit(before: hline('a'), after: hline('a', p: 1)),
      ]),
    );
    await pumpEventQueue();
    expect(bloc.state.drawings, [hline('a')]);
    expect(bloc.state.failure, const StorageFailure('disk'));
    expect(bloc.state.canUndo, isFalse);
    expect(bloc.state.revision, rev + 1);
    await bloc.close();
  });

  test(
    'the history keeps the last ${DrawingsBloc.historyLimit} steps',
    () async {
      final bloc = await opened();
      for (var i = 0; i <= DrawingsBloc.historyLimit; i++) {
        bloc.add(DrawingsStepCommitted([DrawingEdit(after: hline('d$i'))]));
      }
      await pumpEventQueue(times: 2000);
      expect(bloc.state.undo, hasLength(DrawingsBloc.historyLimit));
      await bloc.close();
    },
  );

  test('positions get their outcomes on open and after an edit', () async {
    const won = PositionResult(
      drawingId: 'p1',
      status: PositionResultStatus.take,
      exitTime: 9,
      r: 2,
    );
    repo.outcomes = {'p1': won};
    final bloc = await opened();
    expect(bloc.state.outcomes, isEmpty);
    bloc.add(DrawingsStepCommitted([DrawingEdit(after: long('p1'))]));
    await pumpEventQueue();
    expect(bloc.state.outcomes, {'p1': won});

    bloc.add(DrawingsStepCommitted([DrawingEdit(before: long('p1'))]));
    await pumpEventQueue();
    bloc.add(const DrawingsOutcomesRequested());
    await pumpEventQueue();
    expect(bloc.state.outcomes, isEmpty);
    await bloc.close();
  });

  test('the same pair on another timeframe keeps its history', () async {
    final bloc = await opened();
    bloc.add(DrawingsStepCommitted([DrawingEdit(after: hline('a'))]));
    await pumpEventQueue();
    bloc.add(const DrawingsOpened(btc, Timeframe.d1, 2));
    await pumpEventQueue();
    expect(bloc.state.canUndo, isTrue);
    expect(bloc.state.timeframe, Timeframe.d1);
    await bloc.close();
  });
}
