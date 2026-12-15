import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sandchart_mobile/core/error/failures.dart';
import 'package:sandchart_mobile/core/usecase/usecase.dart';
import 'package:sandchart_mobile/features/settings/domain/entities/engine_module.dart';
import 'package:sandchart_mobile/features/settings/domain/usecases/modules_usecases.dart';
import 'package:sandchart_mobile/features/settings/presentation/cubit/modules_cubit.dart';

class _MockGet extends Mock implements GetModules;

class _MockSet extends Mock implements SetModuleEnabled;

class _MockClear extends Mock implements ClearModuleData;

const binanceOn = EngineModule(
  id: 'binance',
  switchKind: ModuleSwitch.defaultOn,
  enabled: true,
  cachedCandles: 500,
  hosts: [],
  sources: ['binance'],
);
final EngineModule binanceOff = binanceOn.copyWith(enabled: false);

void main() {
  late _MockGet get;
  late _MockSet set;
  late _MockClear clear;

  setUpAll(() {
    registerFallbackValue(const NoParams());
    registerFallbackValue(const ModuleToggle('x', enabled: true));
  });

  setUp(() {
    get = _MockGet();
    set = _MockSet();
    clear = _MockClear();
  });

  ModulesCubit build() => ModulesCubit(get, set, clear);

  blocTest<ModulesCubit, ModulesState>(
    'load shows loading, then the modules',
    setUp: () =>
        when(() => get(any()))
            .thenAnswer((_) async => const Right([binanceOn])),
    build: build,
    act: (c) => c.load(),
    expect: () => const [
      ModulesState(status: ModulesStatus.loading),
      ModulesState(status: ModulesStatus.ready, modules: [binanceOn]),
    ],
  );

  blocTest<ModulesCubit, ModulesState>(
    'load failure',
    setUp: () =>
        when(() => get(any()))
            .thenAnswer((_) async => const Left(StorageFailure('db'))),
    build: build,
    act: (c) => c.load(),
    expect: () => const [
      ModulesState(status: ModulesStatus.loading),
      ModulesState(
        status: ModulesStatus.failure,
        failure: StorageFailure('db'),
      ),
    ],
  );

  blocTest<ModulesCubit, ModulesState>(
    'setEnabled marks the module busy, switches it and reads the state back',
    setUp: () {
      when(() => set(any())).thenAnswer((_) async => const Right(unit));
      when(() => get(any())).thenAnswer((_) async => Right([binanceOff]));
    },
    build: build,
    seed: () =>
        const ModulesState(status: ModulesStatus.ready, modules: [binanceOn]),
    act: (c) => c.setEnabled('binance', enabled: false),
    expect: () => [
      const ModulesState(
        status: ModulesStatus.ready,
        modules: [binanceOn],
        busy: 'binance',
      ),
      const ModulesState(status: ModulesStatus.ready, modules: [binanceOn]),
      ModulesState(status: ModulesStatus.ready, modules: [binanceOff]),
    ],
    verify: (_) =>
        verify(() => set(const ModuleToggle('binance', enabled: false)))
            .called(1),
  );

  blocTest<ModulesCubit, ModulesState>(
    'clearData reports how many candles went',
    setUp: () {
      when(() => clear('binance')).thenAnswer((_) async => const Right(500));
      when(
        () => get(any()),
      ).thenAnswer((_) async => Right([binanceOff.copyWith(cachedCandles: 0)]));
    },
    build: build,
    seed: () =>
        ModulesState(status: ModulesStatus.ready, modules: [binanceOff]),
    act: (c) => c.clearData('binance'),
    skip: 1,
    expect: () => [
      isA<ModulesState>().having(
        (s) => s.notice,
        'notice',
        isA<DataCleared>().having((n) => n.candles, 'candles', 500),
      ),
      isA<ModulesState>().having(
        (s) => s.modules.single.cachedCandles,
        'candles',
        0,
      ),
    ],
  );

  blocTest<ModulesCubit, ModulesState>(
    'a refused switch becomes a notice',
    setUp: () {
      when(() => set(any()))
          .thenAnswer((_) async => const Left(InvalidInputFailure('fixed')));
      when(() => get(any())).thenAnswer((_) async => const Right([binanceOn]));
    },
    build: build,
    seed: () =>
        const ModulesState(status: ModulesStatus.ready, modules: [binanceOn]),
    act: (c) => c.setEnabled('updates', enabled: false),
    skip: 1,
    expect: () => [
      isA<ModulesState>().having(
        (s) => s.notice,
        'notice',
        isA<ActionFailed>(),
      ),
    ],
  );
}
