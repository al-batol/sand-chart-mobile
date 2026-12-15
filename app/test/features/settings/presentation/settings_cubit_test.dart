import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sandchart_mobile/core/error/failures.dart';
import 'package:sandchart_mobile/core/usecase/usecase.dart';
import 'package:sandchart_mobile/features/settings/domain/entities/app_settings.dart';
import 'package:sandchart_mobile/features/settings/domain/usecases/settings_usecases.dart';
import 'package:sandchart_mobile/features/settings/presentation/cubit/settings_cubit.dart';

class _MockWatch extends Mock implements WatchSettings;

class _MockUpdate extends Mock implements UpdateSetting;

void main() {
  late _MockWatch watch;
  late _MockUpdate update;
  const light = AppSettings({'appearance.theme': 'light'});

  setUpAll(() {
    registerFallbackValue(const NoParams());
    registerFallbackValue(const SettingUpdate('k', 'v'));
  });

  setUp(() {
    watch = _MockWatch();
    update = _MockUpdate();
  });

  blocTest<SettingsCubit, SettingsState>(
    'start follows the engine settings and keeps the last good ones on failure',
    setUp: () => when(() => watch(any())).thenAnswer(
      (_) =>
          Stream.fromIterable(const [Right(light), Left(StorageFailure('db'))]),
    ),
    build: () => SettingsCubit(watch, update),
    act: (c) => c.start(),
    expect: () => const [
      SettingsState(status: SettingsStatus.ready, settings: light),
      SettingsState(
        status: SettingsStatus.failure,
        settings: light,
        failure: StorageFailure('db'),
      ),
    ],
  );

  blocTest<SettingsCubit, SettingsState>(
    'set stores through the use case and emits nothing on success',
    setUp: () =>
        when(() => update(any())).thenAnswer((_) async => const Right(unit)),
    build: () => SettingsCubit(watch, update),
    act: (c) => c.set(SettingUpdate.theme(ThemeChoice.light)),
    expect: () => const <SettingsState>[],
    verify: (_) =>
        verify(() => update(const SettingUpdate('appearance.theme', 'light')))
            .called(1),
  );

  blocTest<SettingsCubit, SettingsState>(
    'a refused value reports the failure',
    setUp: () =>
        when(() => update(any()))
            .thenAnswer((_) async => const Left(InvalidInputFailure('no'))),
    build: () => SettingsCubit(watch, update),
    act: (c) => c.set(const SettingUpdate('appearance.theme', 'pink')),
    expect: () => const [
      SettingsState(
        status: SettingsStatus.failure,
        failure: InvalidInputFailure('no'),
      ),
    ],
  );

  test('close cancels the engine subscription', () async {
    final changes = StreamController<Either<Failure, AppSettings>>();
    when(() => watch(any())).thenAnswer((_) => changes.stream);
    final cubit = SettingsCubit(watch, update)..start();
    expect(changes.hasListener, isTrue);
    await cubit.close();
    expect(changes.hasListener, isFalse);
  });
}
