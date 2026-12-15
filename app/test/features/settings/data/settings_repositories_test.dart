import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sandchart_bridge/sandchart_bridge.dart';
import 'package:sandchart_mobile/core/error/failures.dart';
import 'package:sandchart_mobile/features/settings/data/datasources/settings_engine_data_source.dart';
import 'package:sandchart_mobile/features/settings/data/repositories/modules_repository_impl.dart';
import 'package:sandchart_mobile/features/settings/data/repositories/settings_repository_impl.dart';
import 'package:sandchart_mobile/features/settings/domain/entities/app_settings.dart';
import 'package:sandchart_mobile/features/settings/domain/entities/engine_module.dart';

class _MockSource extends Mock implements SettingsDataSource;

const _invalid = BridgeError(
  kind: BridgeErrorKind.invalidInput,
  message: 'appearance.theme: "pink" is not one of dark, light',
);

void main() {
  late _MockSource source;
  setUp(() => source = _MockSource());

  group('SettingsRepositoryImpl', () {
    test('load decodes the JSON values', () async {
      when(source.settings).thenAnswer(
        (_) async => const [
          SettingDto(key: 'appearance.theme', valueJson: '"light"'),
          SettingDto(key: 'alerts.volume', valueJson: '70'),
          SettingDto(key: 'chart.magnet', valueJson: 'false'),
        ],
      );
      final s = (await SettingsRepositoryImpl(
        source,
      ).load()).getOrElse((f) => throw StateError('$f'));
      expect(s.theme, ThemeChoice.light);
      expect(s.values['alerts.volume'], 70);
      expect(s.values['chart.magnet'], false);
    });

    test('update encodes the value as JSON', () async {
      when(() => source.setSetting(any(), any())).thenAnswer((_) async {});
      final r = await SettingsRepositoryImpl(source)
          .update(SettingUpdate.candles(CandleColors.safe));
      expect(r, const Right<Failure, Unit>(unit));
      verify(() => source.setSetting('appearance.candles', '"safe"')).called(1);
    });

    test('a refused value becomes an InvalidInputFailure', () async {
      when(() => source.setSetting(any(), any())).thenThrow(_invalid);
      final r = await SettingsRepositoryImpl(source)
          .update(const SettingUpdate('appearance.theme', 'pink'));
      expect(r, Left<Failure, Unit>(InvalidInputFailure(_invalid.message)));
    });

    test('watch yields the settings, then folds in each change', () async {
      final changes = StreamController<List<SettingDto>>();
      when(source.watchSettings).thenAnswer((_) => changes.stream);
      when(source.settings).thenAnswer(
        (_) async => const [
          SettingDto(key: 'appearance.theme', valueJson: '"dark"'),
          SettingDto(key: 'appearance.candles', valueJson: '"mono"'),
        ],
      );
      final seen = <AppSettings>[];
      final sub = SettingsRepositoryImpl(source)
          .watch()
          .listen((e) => seen.add(e.getOrElse((f) => throw StateError('$f'))));
      await pumpEventQueue();
      changes.add(const [
        SettingDto(key: 'appearance.candles', valueJson: '"classic"'),
      ]);
      await pumpEventQueue();
      expect(seen.map((s) => (s.theme, s.candles)), [
        (ThemeChoice.dark, CandleColors.mono),
        (ThemeChoice.dark, CandleColors.classic),
      ]);
      await sub.cancel();
      expect(changes.hasListener, isFalse);
    });
  });

  group('ModulesRepositoryImpl', () {
    final dto = ModuleDto(
      id: 'binance',
      switchKind: ModuleSwitchDto.defaultOn,
      enabled: true,
      candles: BigInt.zero,
      hosts: const [
        HostDto(
          scheme: 'https',
          name: 'data-api.binance.vision',
          port: 443,
          role: HostRoleDto.primary,
          purpose: 'market_data',
        ),
      ],
      sources: const ['binance'],
    );

    test('maps modules and hosts', () {
      final m = ModulesRepositoryImpl.mapModule(
        ModuleDto(
          id: dto.id,
          switchKind: ModuleSwitchDto.optIn,
          enabled: dto.enabled,
          candles: BigInt.from(1234),
          hosts: dto.hosts,
          sources: dto.sources,
        ),
      );
      expect(m.switchKind, ModuleSwitch.optIn);
      expect(m.cachedCandles, 1234);
      expect(m.hosts.single.role, HostRole.primary);
      expect(m.hosts.single.address, 'https://data-api.binance.vision');
    });

    test('clearData returns the count; errors become failures', () async {
      when(() => source.clearModuleData('binance'))
          .thenAnswer((_) async => BigInt.from(7));
      expect(
        await ModulesRepositoryImpl(source).clearData('binance'),
        const Right<Failure, int>(7),
      );
      when(() => source.setModuleEnabled('updates', enabled: false))
          .thenThrow(_invalid);
      expect(
        await ModulesRepositoryImpl(source)
            .setEnabled('updates', enabled: false),
        isA<Left<Failure, Unit>>(),
      );
      when(source.modules).thenThrow(StateError('boom'));
      expect(
        await ModulesRepositoryImpl(source).modules(),
        isA<Left<Failure, List<EngineModule>>>(),
      );
    });
  });
}
