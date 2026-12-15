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
  String get marketSearchTitle => 'Search pairs';

  @override
  String get marketSearchHint => 'Symbol, for example BTCUSDT';

  @override
  String get marketSearchPrompt => 'Type a symbol to find a pair';

  @override
  String get marketSearchClear => 'Clear';

  @override
  String get marketSearchSyncing => 'Updating the pair list…';

  @override
  String get marketSearchSyncFailed =>
      'The pair list could not be updated. Showing saved pairs.';

  @override
  String get marketWatchlistTitle => 'Watchlist';

  @override
  String get marketWatchlistEmptyTitle => 'Your watchlist is empty';

  @override
  String get marketWatchlistEmptyMessage =>
      'Add pairs to follow their price and 24 h change.';

  @override
  String get marketAddPairs => 'Add pairs';

  @override
  String get marketAddToWatchlist => 'Add to watchlist';

  @override
  String get marketRemoveFromWatchlist => 'Remove from watchlist';

  @override
  String get marketReorder => 'Drag to reorder';

  @override
  String get marketQuotesFailed => 'Prices could not be updated';

  @override
  String get marketEditFailed => 'The watchlist could not be saved';

  @override
  String get marketNoPrice => 'No price';

  @override
  String get marketErrorProvider =>
      'The exchange could not be reached. Check your connection.';

  @override
  String get marketErrorModuleOff =>
      'This data source is turned off in Settings.';

  @override
  String get marketErrorStorage => 'Saved data could not be read.';

  @override
  String marketSearchNoResults(String query) {
    return 'No pairs match \"$query\"';
  }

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

  @override
  String get commonCancel => 'Cancel';

  @override
  String get modulesIntro =>
      'Each module is a data source. A module that is off contacts none of its hosts; its cached data stays until you clear it.';

  @override
  String get modulesAlwaysOn => 'Always on';

  @override
  String modulesCachedCandles(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString cached candles',
      one: '1 cached candle',
      zero: 'No cached candles',
    );
    return '$_temp0';
  }

  @override
  String get modulesClearData => 'Clear cached data';

  @override
  String get modulesClearNeedsOff => 'Turn the module off to clear its data.';

  @override
  String modulesClearTitle(String module) {
    return 'Clear $module data?';
  }

  @override
  String get modulesClearBody =>
      'Cached candles are deleted. Pairs, watchlist, drawings and alerts stay.';

  @override
  String modulesCleared(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString candles deleted',
      one: '1 candle deleted',
      zero: 'Nothing to clear',
    );
    return '$_temp0';
  }

  @override
  String get modulesActionFailed => 'The module could not be changed';

  @override
  String get moduleBinance => 'Binance spot';

  @override
  String get moduleUpdates => 'App updates';

  @override
  String get hostPurposeMarketData => 'Market data';

  @override
  String get hostPurposeLiveCandles => 'Live candles';

  @override
  String get hostPurposeUpdateCheck => 'Update check';

  @override
  String get hostPurposeUpdateFile => 'Update download';

  @override
  String get hostRolePrimary => 'primary';

  @override
  String get hostRoleFallback => 'fallback';

  @override
  String get hostRoleOnDemand => 'on request';
}
