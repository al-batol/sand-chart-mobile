import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import 'package:sandchart_mobile/core/error/failures.dart';
import 'package:sandchart_mobile/core/usecase/usecase.dart';
import 'package:sandchart_mobile/features/chart/domain/entities/instrument.dart';
import 'package:sandchart_mobile/features/chart/domain/entities/timeframe.dart';
import 'package:sandchart_mobile/features/indicators/domain/entities/chart_indicator.dart';
import 'package:sandchart_mobile/features/indicators/domain/entities/indicator.dart';
import 'package:sandchart_mobile/features/indicators/domain/entities/indicator_param.dart';
import 'package:sandchart_mobile/features/indicators/domain/repositories/indicators_repository.dart';
import 'package:sandchart_mobile/features/indicators/domain/usecases/catalog_usecases.dart';
import 'package:sandchart_mobile/features/indicators/domain/usecases/chart_indicator_usecases.dart';

import '../fixtures.dart';

class _MockRepo extends Mock implements IndicatorsRepository {}

class _MockPicker extends Mock implements IndicatorFilePicker {}

void main() {
  late _MockRepo repo;
  late _MockPicker picker;
  final file = PickedFile(name: 'x.wasm', bytes: Uint8List.fromList([0, 97]));
  const inspection = IndicatorInspection(meta: customMeta);

  setUpAll(() {
    registerFallbackValue(Uint8List(0));
    registerFallbackValue(<ChartIndicator>[]);
    registerFallbackValue(const InstrumentId.binance('X'));
    registerFallbackValue(Timeframe.h1);
  });

  setUp(() {
    repo = _MockRepo();
    picker = _MockPicker();
  });

  test('LoadIndicatorCatalog passes the repository result', () async {
    when(() => repo.catalog()).thenAnswer((_) async => const Right(catalog));
    expect(
      await LoadIndicatorCatalog(repo)(const NoParams()),
      const Right<Failure, IndicatorCatalog>(catalog),
    );
  });

  group('PickIndicatorFile', () {
    test('a cancelled pick inspects nothing', () async {
      when(() => picker.pickWasm()).thenAnswer((_) async => const Right(null));
      final r = await PickIndicatorFile(picker, repo)(const NoParams());
      expect(r, const Right<Failure, Object?>(null));
      verifyNever(() => repo.inspect(any()));
    });

    test('a picked file is inspected', () async {
      when(() => picker.pickWasm()).thenAnswer((_) async => Right(file));
      when(() => repo.inspect(file.bytes))
          .thenAnswer((_) async => const Right(inspection));
      final r = await PickIndicatorFile(picker, repo)(const NoParams());
      expect(r.getRight().toNullable(), (file, inspection));
    });

    test('a refused file is the engine failure', () async {
      when(() => picker.pickWasm()).thenAnswer((_) async => Right(file));
      when(() => repo.inspect(any())).thenAnswer(
        (_) async => const Left(InvalidInputFailure('not a component')),
      );
      final r = await PickIndicatorFile(picker, repo)(const NoParams());
      expect(r.getLeft().toNullable(), isA<InvalidInputFailure>());
    });

    test('a picker failure stops there', () async {
      when(() => picker.pickWasm())
          .thenAnswer((_) async => const Left(UnexpectedFailure('io')));
      final r = await PickIndicatorFile(picker, repo)(const NoParams());
      expect(r.isLeft(), isTrue);
      verifyNever(() => repo.inspect(any()));
    });
  });

  test('InstallIndicator installs the bytes', () async {
    when(() => repo.install(file.bytes))
        .thenAnswer((_) async => const Right(custom));
    expect(
      (await InstallIndicator(repo)(file)).getRight().toNullable(),
      custom,
    );
  });

  test('UninstallIndicator', () async {
    when(() => repo.uninstall('egate.mtf'))
        .thenAnswer((_) async => const Right(unit));
    expect((await UninstallIndicator(repo)('egate.mtf')).isRight(), isTrue);
  });

  test('LoadChartIndicators', () async {
    when(() => repo.chartIndicators())
        .thenAnswer((_) async => const Right([sma20, rsi14]));
    final r = await LoadChartIndicators(repo)(const NoParams());
    expect(r.getRight().toNullable(), [sma20, rsi14]);
  });

  group('SaveChartIndicators', () {
    test('saves accepted parameters', () async {
      when(() => repo.saveChartIndicators(any()))
          .thenAnswer((_) async => const Right(unit));
      final r = await SaveChartIndicators(repo)(([sma20, rsi14], catalog));
      expect(r.isRight(), isTrue);
      verify(() => repo.saveChartIndicators([sma20, rsi14])).called(1);
    });

    test('refuses an out-of-range value before the engine', () async {
      final bad = sma20.copyWith(params: {'period': const IntParam(0)});
      final r = await SaveChartIndicators(repo)(([bad], catalog));
      expect(r.getLeft().toNullable(), isA<InvalidInputFailure>());
      verifyNever(() => repo.saveChartIndicators(any()));
    });

    test('refuses an unknown parameter', () async {
      final bad = sma20.copyWith(params: {'nope': const IntParam(3)});
      final r = await SaveChartIndicators(repo)(([bad], catalog));
      expect(r.isLeft(), isTrue);
    });

    test('keeps indicators of modules that failed to load', () async {
      when(() => repo.saveChartIndicators(any()))
          .thenAnswer((_) async => const Right(unit));
      const orphan = ChartIndicator(
        instance: 'o',
        moduleId: 'gone.module',
        params: {'x': IntParam(-1)},
      );
      final r = await SaveChartIndicators(repo)(([orphan], catalog));
      expect(r.isRight(), isTrue);
    });
  });

  test('NewChartIndicator takes the defaults and a fresh id', () {
    when(() => repo.newInstanceId()).thenReturn('new-1');
    final item = NewChartIndicator(repo)(sma);
    expect(item.instance, 'new-1');
    expect(item.moduleId, 'builtin.sma');
    expect(item.params, {
      'period': const IntParam(14),
      'source': const ChoiceParam('close'),
    });
    expect(item.hidden, isFalse);
  });

  test('ComputeIndicators passes pair, timeframe and first bar', () async {
    const id = InstrumentId.binance('BTCUSDT');
    when(
      () => repo.compute(id, Timeframe.h4, 1000),
    ).thenAnswer((_) async => const Right([IndicatorResult(instance: 'i1')]));
    final r = await ComputeIndicators(repo)(
      const ComputeIndicatorsParams(
        id: id,
        timeframe: Timeframe.h4,
        fromTime: 1000,
      ),
    );
    expect(r.getRight().toNullable(), const [IndicatorResult(instance: 'i1')]);
  });
}
