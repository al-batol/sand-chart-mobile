import 'dart:typed_data';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';

import 'package:sandchart_mobile/core/error/failures.dart';
import 'package:sandchart_mobile/features/chart/domain/entities/instrument.dart';
import 'package:sandchart_mobile/features/chart/domain/entities/timeframe.dart';
import 'package:sandchart_mobile/features/indicators/domain/entities/chart_indicator.dart';
import 'package:sandchart_mobile/features/indicators/domain/entities/indicator.dart';
import 'package:sandchart_mobile/features/indicators/domain/entities/indicator_param.dart';
import 'package:sandchart_mobile/features/indicators/domain/repositories/indicators_repository.dart';
import 'package:sandchart_mobile/features/indicators/domain/usecases/catalog_usecases.dart';
import 'package:sandchart_mobile/features/indicators/domain/usecases/chart_indicator_usecases.dart';
import 'package:sandchart_mobile/features/indicators/presentation/cubit/indicators_cubit.dart';

import '../fake_indicators_repository.dart';
import '../fixtures.dart';

const IndicatorCatalog _catalog = catalog;

class _Repo extends FakeIndicatorsRepository {
  _Repo() : super(catalogValue: _catalog);

  Failure? catalogFailure;
  Failure? computeFailure;
  Failure? installFailure;
  int computes = 0;
  final List<String> uninstalled = [];

  @override
  Future<Either<Failure, IndicatorCatalog>> catalog() async =>
      catalogFailure == null ? Right(catalogValue) : Left(catalogFailure!);

  @override
  Future<Either<Failure, List<IndicatorResult>>> compute(
    InstrumentId id,
    Timeframe timeframe,
    int fromTime,
  ) async {
    computes++;
    return computeFailure == null ? Right(results) : Left(computeFailure!);
  }

  @override
  Future<Either<Failure, IndicatorDefinition>> install(Uint8List bytes) async =>
      installFailure == null ? const Right(custom) : Left(installFailure!);

  @override
  Future<Either<Failure, Unit>> uninstall(String id) async {
    uninstalled.add(id);
    return const Right(unit);
  }
}

class _Picker implements IndicatorFilePicker {
  PickedFile? file;

  @override
  Future<Either<Failure, PickedFile?>> pickWasm() async => Right(file);
}

IndicatorsCubit _cubit(_Repo r, [_Picker? picker]) => IndicatorsCubit(
  LoadIndicatorCatalog(r),
  LoadChartIndicators(r),
  SaveChartIndicators(r),
  NewChartIndicator(r),
  ComputeIndicators(r),
  PickIndicatorFile(picker ?? _Picker(), r),
  InstallIndicator(r),
  UninstallIndicator(r),
);

const _id = InstrumentId.binance('BTCUSDT');

void main() {
  late _Repo repo;

  setUp(() => repo = _Repo()..items = [sma20]);

  blocTest<IndicatorsCubit, IndicatorsState>(
    'load reads the catalog and the chart list',
    build: () => _cubit(repo),
    act: (c) => c.load(),
    expect: () => [
      const IndicatorsState(status: IndicatorsStatus.loading),
      const IndicatorsState(
        status: IndicatorsStatus.ready,
        catalog: catalog,
        items: [sma20],
        revision: 1,
      ),
    ],
  );

  blocTest<IndicatorsCubit, IndicatorsState>(
    'a failed load reports it',
    build: () => _cubit(repo..catalogFailure = const StorageFailure('db')),
    act: (c) => c.load(),
    skip: 1,
    expect: () => [
      const IndicatorsState(
        status: IndicatorsStatus.failure,
        failure: StorageFailure('db'),
      ),
    ],
  );

  test('add appends with defaults and bumps the revision', () async {
    final c = _cubit(repo);
    await c.load();
    expect(await c.add(rsi), isNull);
    expect(c.state.items.map((i) => i.moduleId), [
      'builtin.sma',
      'builtin.rsi',
    ]);
    expect(c.state.items.last.params, {'period': const IntParam(14)});
    expect(c.state.revision, 2);
    expect(repo.items, c.state.items);
    await c.close();
  });

  test('update, hide and remove are stored', () async {
    final c = _cubit(repo);
    await c.load();
    await c.update(sma20.copyWith(params: {'period': const IntParam(50)}));
    expect(repo.items.single.params['period'], const IntParam(50));
    await c.toggleHidden('i1');
    expect(c.state.items.single.hidden, isTrue);
    await c.remove('i1');
    expect(c.state.items, isEmpty);
    expect(repo.items, isEmpty);
    await c.close();
  });

  test('an invalid value is refused and nothing changes', () async {
    final c = _cubit(repo);
    await c.load();
    final f = await c.update(
      sma20.copyWith(params: {'period': const IntParam(0)}),
    );
    expect(f, isA<InvalidInputFailure>());
    expect(c.state.items, [sma20]);
    await c.close();
  });

  test('compute keeps results by instance, drops removed ones', () async {
    repo.results = [const IndicatorResult(instance: 'i1', firstTime: 5)];
    final c = _cubit(repo);
    await c.load();
    await c.compute(_id, Timeframe.h1, 5);
    expect(c.state.results.keys, ['i1']);
    await c.remove('i1');
    expect(c.state.results, isEmpty);
    await c.close();
  });

  test('nothing visible means no engine call', () async {
    repo.items = [sma20.copyWith(hidden: true)];
    final c = _cubit(repo);
    await c.load();
    await c.compute(_id, Timeframe.h1, 0);
    expect(repo.computes, 0);
    await c.close();
  });

  test('a stale compute answer is dropped', () async {
    final c = _cubit(repo);
    await c.load();
    repo.results = [const IndicatorResult(instance: 'old')];
    final first = c.compute(_id, Timeframe.h1, 0);
    repo.results = [const IndicatorResult(instance: 'i1')];
    await c.compute(_id, Timeframe.h1, 0);
    await first;
    expect(c.state.results.keys, ['i1']);
    await c.close();
  });

  test('a compute failure is kept on the state', () async {
    final c = _cubit(repo..computeFailure = const UnexpectedFailure('x'));
    await c.load();
    await c.compute(_id, Timeframe.h1, 0);
    expect(c.state.failure, const UnexpectedFailure('x'));
    await c.close();
  });

  test('pick, install and uninstall', () async {
    final picker = _Picker();
    final c = _cubit(repo, picker);
    await c.load();
    expect((await c.pickFile()).getRight().toNullable(), isNull);
    final file = PickedFile(name: 'a.wasm', bytes: Uint8List(1));
    expect((await c.install(file)).getRight().toNullable(), custom);
    expect(c.state.revision, 2); // reloaded
    expect(await c.uninstall('egate.mtf'), isNull);
    expect(repo.uninstalled, ['egate.mtf']);
    await c.close();
  });

  test('a refused install does not reload', () async {
    final c = _cubit(repo..installFailure = const InvalidInputFailure('no'));
    await c.load();
    final r = await c.install(PickedFile(name: 'a', bytes: Uint8List(1)));
    expect(r.isLeft(), isTrue);
    expect(c.state.revision, 1);
    await c.close();
  });

  test('metaOf', () {
    const s = IndicatorsState(catalog: catalog);
    expect(s.metaOf(sma20), smaMeta);
    expect(
      s.metaOf(const ChartIndicator(instance: 'x', moduleId: 'none')),
      isNull,
    );
  });
}
