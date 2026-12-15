// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Sandchart';

  @override
  String get navChart => 'Chart';

  @override
  String get navWatchlist => 'Watchlist';

  @override
  String get navAlerts => 'Alerts';

  @override
  String get navSettings => 'Settings';

  @override
  String get commonErrorTitle => 'Something went wrong';

  @override
  String get commonRetry => 'Try again';

  @override
  String commonComingSoon(String milestone) {
    return 'Arrives in $milestone';
  }

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsModules => 'Modules and hosts';

  @override
  String get settingsAbout => 'About';

  @override
  String get aboutAppName => 'Sandchart mobile';

  @override
  String get aboutBridge => 'Bridge';

  @override
  String get aboutCore => 'Sandchart core';

  @override
  String get aboutLicence => 'Licence';

  @override
  String get settingsAppearance => 'Appearance';

  @override
  String get settingsTheme => 'Theme';

  @override
  String get settingsThemeDark => 'Dark';

  @override
  String get settingsThemeLight => 'Light';

  @override
  String get settingsCandles => 'Candle colours';

  @override
  String get settingsCandlesMono => 'Mono';

  @override
  String get settingsCandlesClassic => 'Classic';

  @override
  String get settingsCandlesSafe => 'Colour-blind safe';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsLanguageAuto => 'Device';

  @override
  String get settingsModulesHint => 'Data sources and the hosts they contact';

  @override
  String get settingsSaveFailed => 'The setting could not be saved';
}
