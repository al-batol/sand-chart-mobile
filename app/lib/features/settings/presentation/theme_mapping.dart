import 'package:material_ui/material_ui.dart';

import 'package:sandchart_mobile/core/theme/chart_theme.dart';
import 'package:sandchart_mobile/features/settings/domain/entities/app_settings.dart';

/// Engine setting values to Flutter theme and locale inputs.
extension AppSettingsTheme on AppSettings {
  ThemeMode get themeMode => switch (theme) {
    ThemeChoice.dark => ThemeMode.dark,
    ThemeChoice.light => ThemeMode.light,
  };

  CandlePreset get candlePreset => candles.preset;

  /// `null` follows the device language.
  Locale? get locale => switch (language) {
    LanguageChoice.auto => null,
    LanguageChoice.en => const Locale('en'),
    LanguageChoice.ru => const Locale('ru'),
  };
}

extension CandleColorsPreset on CandleColors {
  CandlePreset get preset => switch (this) {
    CandleColors.mono => CandlePreset.monochrome,
    CandleColors.classic => CandlePreset.greenRed,
    CandleColors.safe => CandlePreset.blueOrange,
  };
}
