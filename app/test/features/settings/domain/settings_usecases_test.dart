import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sandchart_mobile/core/error/failures.dart';
import 'package:sandchart_mobile/core/usecase/usecase.dart';
import 'package:sandchart_mobile/features/settings/domain/entities/app_settings.dart';
import 'package:sandchart_mobile/features/settings/domain/entities/engine_module.dart';
import 'package:sandchart_mobile/features/settings/domain/repositories/modules_repository.dart';
import 'package:sandchart_mobile/features/settings/domain/repositories/settings_repository.dart';
import 'package:sandchart_mobile/features/settings/domain/usecases/modules_usecases.dart';
import 'package:sandchart_mobile/features/settings/domain/usecases/settings_usecases.dart';

class _MockSettings extends Mock implements SettingsRepository;

class _MockModules extends Mock implements ModulesRepository;

void main() {
  const light = AppSettings({'appearance.theme': 'light'});

  group('AppSettings', () {
    test('typed getters read engine codes and fall back to defaults', () {
      const s = AppSettings({
        'appearance.theme': 'light',
        'appearance.language': 'ru',
        'appearance.candles': 'safe',
        'chart.magnet': true,
      });
      expect(s.theme, ThemeChoice.light);
      expect(s.language, LanguageChoice.ru);
      expect(s.candles, CandleColors.safe);
      expect(s.boolOf('chart.magnet'), isTrue);
      expect(s.boolOf('missing', orElse: true), isTrue);
      expect(s.stringOf('chart.magnet'), isNull);

      const odd = AppSettings({'appearance.theme': 'pink'});
      expect(odd.theme, ThemeChoice.dark);
      expect(odd.language, LanguageChoice.auto);
      expect(odd.candles, CandleColors.mono);
    });

    test('merge writes changes over the old values', () {
      final merged = AppSettings.defaults.merge({'appearance.theme': 'light'});
      expect(merged.theme, ThemeChoice.light);
      expect(merged.candles, CandleColors.mono);
    });

    test('typed updates carry the engine code', () {
      expect(
        SettingUpdate.candles(CandleColors.classic),
        const SettingUpdate('appearance.candles', 'classic'),
      );
      expect(SettingUpdate.language(LanguageChoice.en).value, 'en');
      expect(SettingUpdate.theme(ThemeChoice.light).key, 'appearance.theme');
    });
  });

  group('settings use cases', () {
    late _MockSettings repo;
    setUp(() => repo = _MockSettings());

    test('GetSettings returns what the repository gives', () async {
      when(repo.load).thenAnswer((_) async => const Right(light));
      expect(
        await GetSettings(repo)(const NoParams()),
        const Right<Failure, AppSettings>(light),
      );
    });

    test('UpdateSetting passes the update through', () async {
      const u = SettingUpdate('appearance.theme', 'light');
      when(() => repo.update(u)).thenAnswer((_) async => const Right(unit));
      expect(await UpdateSetting(repo)(u), const Right<Failure, Unit>(unit));
      verify(() => repo.update(u)).called(1);
    });

    test('WatchSettings streams the repository', () {
      when(repo.watch)
          .thenAnswer((_) => Stream.value(const Left(StorageFailure('db'))));
      expect(
        WatchSettings(repo)(const NoParams()),
        emits(const Left<Failure, AppSettings>(StorageFailure('db'))),
      );
    });
  });

  group('module use cases', () {
    late _MockModules repo;
    setUp(() => repo = _MockModules());

    test('GetModules, SetModuleEnabled and ClearModuleData delegate', () async {
      when(repo.modules).thenAnswer((_) async => const Right([]));
      when(() => repo.setEnabled('binance', enabled: false))
          .thenAnswer((_) async => const Right(unit));
      when(() => repo.clearData('binance'))
          .thenAnswer((_) async => const Right(42));

      expect(
        await GetModules(repo)(const NoParams()),
        isA<Right<Failure, List<EngineModule>>>(),
      );
      await SetModuleEnabled(repo)(
        const ModuleToggle('binance', enabled: false),
      );
      verify(() => repo.setEnabled('binance', enabled: false)).called(1);
      expect(
        await ClearModuleData(repo)('binance'),
        const Right<Failure, int>(42),
      );
    });

    test('EngineModule rules', () {
      const m = EngineModule(
        id: 'binance',
        switchKind: ModuleSwitch.defaultOn,
        enabled: true,
        cachedCandles: 10,
        hosts: [
          ModuleHost(
            scheme: 'wss',
            name: 'stream.binance.com',
            port: 9443,
            role: HostRole.primary,
            purpose: 'live_candles',
          ),
          ModuleHost(
            scheme: 'https',
            name: 'github.com',
            port: 443,
            role: HostRole.primary,
            purpose: 'update_check',
          ),
        ],
        sources: ['binance'],
      );
      expect(m.canToggle, isTrue);
      expect(m.canClear, isFalse); // still on
      expect(m.copyWith(enabled: false).canClear, isTrue);
      expect(m.hosts[0].address, 'wss://stream.binance.com:9443');
      expect(m.hosts[1].address, 'https://github.com');
    });
  });
}
