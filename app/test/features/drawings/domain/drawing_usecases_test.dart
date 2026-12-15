import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';

import 'package:sandchart_mobile/core/error/failures.dart';
import 'package:sandchart_mobile/features/chart/domain/entities/timeframe.dart';
import 'package:sandchart_mobile/features/drawings/domain/entities/drawing.dart';
import 'package:sandchart_mobile/features/drawings/domain/usecases/drawing_usecases.dart';

import '../fake_drawings_repository.dart';
import '../fixtures.dart';

void main() {
  late FakeDrawingsRepository repo;

  setUp(() => repo = FakeDrawingsRepository());

  test('a step deletes, then saves, in one go', () async {
    repo.store['old'] = hline('old');
    final step = [
      DrawingEdit(before: hline('old')),
      DrawingEdit(after: hline('new', p: 1)),
    ];
    final r = await ApplyDrawingStep(repo)(step);
    expect(r.getOrElse((_) => []), [hline('new', p: 1)]);
    expect(repo.store.keys, ['new']);
  });

  test('a failed save fails the step', () async {
    repo.failNextSave = const StorageFailure('disk');
    final r = await ApplyDrawingStep(repo)([DrawingEdit(after: hline('a'))]);
    expect(r, const Left<Failure, List<Drawing>>(StorageFailure('disk')));
  });

  test('the inverse of a step undoes it, in reverse order', () {
    final a = hline('a');
    final b = hline('a', p: 5);
    final step = [
      DrawingEdit(before: a, after: b),
      DrawingEdit(after: hline('c')),
    ];
    expect(inverseOf(step), [
      DrawingEdit(before: hline('c')),
      DrawingEdit(before: b, after: a),
    ]);
  });

  test('no positions asks the engine nothing', () async {
    final r = await LoadPositionOutcomes(repo)(
      const PositionOutcomesParams(btc, Timeframe.h1, []),
    );
    expect(r.isRight(), isTrue);
    expect(r.getOrElse((_) => []), isEmpty);
  });

  test("loads the pair's drawings in paint order", () async {
    repo.store
      ..['b'] = hline('b', z: 2)
      ..['a'] = hline('a', z: 1);
    final r = await LoadDrawings(repo)(btc);
    expect(r.getOrElse((_) => []).map((d) => d.id), ['a', 'b']);
  });
}
