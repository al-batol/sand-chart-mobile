import 'package:equatable/equatable.dart';

/// Keys of the engine's settings (`sandchart_core::settings::SETTINGS`) that
/// the mobile app reads. Other features add theirs here when they need them.
abstract final class SettingKeys {
  static const String theme = 'appearance.theme';
  static const String language = 'appearance.language';
  static const String candles = 'appearance.candles';
  static const String chartType = 'chart.type';
  static const String volumeMode = 'chart.volumeMode';
  static const String restoreLast = 'chart.restoreLast';
  static const String lastInstrument = 'chart.lastInstrument';
  static const String lastTimeframe = 'chart.lastTimeframe';
  static const String alertsSound = 'alerts.sound';
}

/// Dark or light. The engine has no "system" value; the desktop app does not
/// either, and both apps share the one database format.
enum ThemeChoice {
  dark('dark'),
  light('light');

  ThemeChoice(this.code);
  final String code;

  static ThemeChoice fromCode(Object? code) =>
      values.firstWhere((v) => v.code == code, orElse: () => dark);
}

/// `auto` follows the device language.
enum LanguageChoice {
  auto('auto'),
  en('en'),
  ru('ru');

  LanguageChoice(this.code);
  final String code;

  static LanguageChoice fromCode(Object? code) =>
      values.firstWhere((v) => v.code == code, orElse: () => auto);
}

/// Candle colour presets: monochrome, classic green/red, colour-blind safe
/// blue/orange.
enum CandleColors {
  mono('mono'),
  classic('classic'),
  safe('safe');

  CandleColors(this.code);
  final String code;

  static CandleColors fromCode(Object? code) =>
      values.firstWhere((v) => v.code == code, orElse: () => mono);
}

/// A view of the engine's settings: every key with its decoded JSON value
/// (`String`, `bool`, `int`), and typed getters for the ones the app uses.
class AppSettings extends Equatable {
  const AppSettings(this.values);

  /// What the app shows before the engine answered: the engine's defaults.
  static const AppSettings defaults = AppSettings({
    SettingKeys.theme: 'dark',
    SettingKeys.language: 'auto',
    SettingKeys.candles: 'mono',
  });

  final Map<String, Object?> values;

  ThemeChoice get theme => ThemeChoice.fromCode(values[SettingKeys.theme]);
  LanguageChoice get language =>
      LanguageChoice.fromCode(values[SettingKeys.language]);
  CandleColors get candles =>
      CandleColors.fromCode(values[SettingKeys.candles]);

  bool boolOf(String key, {bool orElse = false}) =>
      values[key] is bool ? values[key]! as bool : orElse;

  String? stringOf(String key) =>
      values[key] is String ? values[key]! as String : null;

  /// These settings with `changed` written over them.
  AppSettings merge(Map<String, Object?> changed) =>
      AppSettings({...values, ...changed});

  @override
  List<Object?> get props => [values];
}

/// One value to store. The engine checks it against the key's kind.
class SettingUpdate extends Equatable {
  const SettingUpdate(this.key, this.value);

  SettingUpdate.theme(ThemeChoice v) : this(SettingKeys.theme, v.code);
  SettingUpdate.language(LanguageChoice v) : this(SettingKeys.language, v.code);
  SettingUpdate.candles(CandleColors v) : this(SettingKeys.candles, v.code);

  final String key;

  /// A `String`, `bool` or `int`.
  final Object value;

  @override
  List<Object?> get props => [key, value];
}
