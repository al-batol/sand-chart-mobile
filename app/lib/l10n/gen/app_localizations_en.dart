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

  @override
  String get alertsNew => 'New alert';

  @override
  String get alertsEmptyTitle => 'No alerts yet';

  @override
  String get alertsEmptyMessage =>
      'Get a notification when a pair reaches a price.';

  @override
  String get alertsActive => 'Active';

  @override
  String get alertsTriggered => 'Triggered';

  @override
  String get alertsDirectionAbove => 'Above';

  @override
  String get alertsDirectionBelow => 'Below';

  @override
  String get alertsDirectionCross => 'Either way';

  @override
  String get alertsLine => 'Line alert';

  @override
  String get alertsPair => 'Pair';

  @override
  String get alertsPrice => 'Price';

  @override
  String get alertsDirection => 'Direction';

  @override
  String get alertsCreate => 'Create';

  @override
  String get alertsCancel => 'Cancel';

  @override
  String get alertsOpenChart => 'Open chart';

  @override
  String get alertsRearm => 'Re-arm';

  @override
  String get alertsDelete => 'Delete';

  @override
  String get alertsDeleted => 'Alert deleted';

  @override
  String get alertsMenu => 'Alert actions';

  @override
  String get alertsInvalidPair => 'Enter a pair such as BTCUSDT';

  @override
  String get alertsInvalidPrice => 'Enter a price above zero, such as 42000.5';

  @override
  String get alertsErrorRefused =>
      'The alert was refused. Check the pair and the price.';

  @override
  String get alertsErrorModuleOff =>
      'This pair\'s data source is turned off in Settings.';

  @override
  String get alertsErrorGeneric =>
      'Something went wrong with the alert. Try again.';

  @override
  String get alertsBackgroundNote =>
      'Alerts are checked while Sandchart runs, also in the background until the system closes the app.';

  @override
  String alertsFiredAt(String price, String time) {
    return 'Fired at $price · $time';
  }

  @override
  String alertsNotifyAbove(String symbol, String price) {
    return '$symbol rose to $price';
  }

  @override
  String alertsNotifyBelow(String symbol, String price) {
    return '$symbol fell to $price';
  }

  @override
  String alertsNotifyCross(String symbol, String price) {
    return '$symbol crossed $price';
  }

  @override
  String get alertsNotifyBody => 'Tap to open the chart.';

  @override
  String get chartSearchPairs => 'Search pairs';

  @override
  String get chartTimeframe => 'Timeframe';

  @override
  String get chartLoadFailed => 'The chart could not be loaded';

  @override
  String get chartErrorProvider =>
      'The exchange did not answer. Check the connection and try again.';

  @override
  String get chartErrorStorage => 'The local database failed.';

  @override
  String get chartErrorUnknownPair =>
      'This pair or timeframe is not known. Pick another one.';

  @override
  String get chartErrorOther => 'Something unexpected happened.';

  @override
  String get chartNoCandles => 'No candles for this pair yet';

  @override
  String get chartCachedWarning =>
      'Exchange unavailable: showing saved candles';

  @override
  String chartModuleOff(String module) {
    return 'The $module module is off: showing saved candles';
  }

  @override
  String get chartReconnecting => 'Reconnecting…';

  @override
  String get chartLoadingOlder => 'Loading older candles';

  @override
  String get chartSetAlert => 'Set alert here';

  @override
  String get replayOpenFromChart => 'Replay';

  @override
  String replayTitle(String name, String timeframe) {
    return 'Replay · $name · $timeframe';
  }

  @override
  String replayStepsOf(String base) {
    return 'steps $base';
  }

  @override
  String get replayNewStart => 'New start';

  @override
  String get replayLeaveTitle => 'Leave the replay?';

  @override
  String get replayLeaveBody => 'The trades of this session will be lost.';

  @override
  String get replayStay => 'Stay';

  @override
  String get replayLeave => 'Leave';

  @override
  String replayOrdersCancelled(String ids) {
    return 'Orders $ids were cancelled by the session';
  }

  @override
  String get replayCaughtUp =>
      'Caught up with real time: the backtest is finished';

  @override
  String get replayAtEnd => 'No more bars to replay';

  @override
  String get replayNewerFailed =>
      'Newer bars could not be loaded; the next step tries again';

  @override
  String get replayPickHint =>
      'Long-press a bar to choose where the replay starts';

  @override
  String get replayStartHere => 'Start here';

  @override
  String get replayRandomStart => 'Random';

  @override
  String get replayPickDate => 'Pick a date';

  @override
  String get replayBuy => 'Buy';

  @override
  String get replaySell => 'Sell';

  @override
  String get replayClosePosition => 'Close';

  @override
  String get replayPlay => 'Play';

  @override
  String get replayPause => 'Pause';

  @override
  String get replayStep => 'Next bar';

  @override
  String replaySpeed(int speed) {
    return '$speed×';
  }

  @override
  String replaySpeedLabel(int speed) {
    return 'Speed: $speed bars per second';
  }

  @override
  String get replaySkipToExit => 'Skip to the trade\'s exit';

  @override
  String get replayLong => 'Long';

  @override
  String get replayShort => 'Short';

  @override
  String replayResultsLine(int count, int winRate, String totalR, String pnl) {
    return '$count trades · $winRate% won · $totalR · $pnl';
  }
}
