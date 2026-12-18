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

  @override
  String get replayOrderTicket => 'Order ticket';

  @override
  String replayTicketTitle(String name) {
    return 'New order · $name';
  }

  @override
  String get replayMarket => 'Market';

  @override
  String get replayLimit => 'Limit';

  @override
  String replayTicketPrice(String quote) {
    return 'Price, $quote';
  }

  @override
  String replayTicketQty(String base) {
    return 'Quantity, $base';
  }

  @override
  String replayTicketMarketAt(String price) {
    return 'Fills at the close of the bar on screen: $price';
  }

  @override
  String get replayStop => 'Stop loss';

  @override
  String get replayTake => 'Take profit';

  @override
  String get replayTicketBadPrice => 'Enter a price above 0';

  @override
  String get replayTicketBadQty => 'Enter a quantity above 0';

  @override
  String get replayTicketBadStop =>
      'The stop must be on the losing side of the entry';

  @override
  String get replayTicketBadTake =>
      'The take must be on the winning side of the entry';

  @override
  String replayTicketNoFunds(String free) {
    return 'Not enough funds: $free free';
  }

  @override
  String replayTicketAbovePosition(String qty) {
    return 'Above the position of $qty';
  }

  @override
  String replayTicketCost(String cost, String free) {
    return 'Cost with fee: $cost of $free free';
  }

  @override
  String replayTicketRisk(String risk, String percent) {
    return 'Risk to the stop: $risk ($percent% of the balance)';
  }

  @override
  String get replayTicketPlaceBuy => 'Place buy order';

  @override
  String get replayTicketPlaceSell => 'Place sell order';

  @override
  String get replayPosition => 'Position';

  @override
  String get replayPendingOrders => 'Pending orders';

  @override
  String get replayAccount => 'Account';

  @override
  String get replayResults => 'Results';

  @override
  String get replayTrades => 'Trades';

  @override
  String get replayNoTrades => 'No trades yet';

  @override
  String get replayUnrealized => 'Unrealized';

  @override
  String get replayTakeEmptyHint => 'Empty removes the take';

  @override
  String get replayUpdateLevels => 'Save';

  @override
  String replayModifyOrder(int id) {
    return 'Change order #$id';
  }

  @override
  String get replayCancelOrder => 'Cancel order';

  @override
  String replayBalance(String quote) {
    return 'Starting balance, $quote';
  }

  @override
  String get replayFeePercent => 'Fee per fill, %';

  @override
  String get replayAccountHint => 'Fixed once the first order is placed.';

  @override
  String get replayStatTrades => 'Trades (won/lost)';

  @override
  String get replayStatWinRate => 'Win rate';

  @override
  String get replayStatTotalR => 'Total R';

  @override
  String get replayStatAverageR => 'Average R';

  @override
  String get replayStatProfitFactor => 'Profit factor';

  @override
  String get replayStatMaxDrawdownR => 'Max drawdown, R';

  @override
  String get replayStatLosingStreak => 'Longest losing streak';

  @override
  String get replayStatNetPnl => 'Net P&L';

  @override
  String get replayStatFees => 'Fees';

  @override
  String get replayStatReturn => 'Return';

  @override
  String get replayStatBalance => 'Balance';

  @override
  String get replayStatMaxDrawdown => 'Max drawdown';

  @override
  String get replayExitTake => 'take';

  @override
  String get replayExitStop => 'stop';

  @override
  String get replayExitManual => 'closed';

  @override
  String get replayExitOpen => 'open';

  @override
  String get replayExitUnfinished => 'unfinished';

  @override
  String get drawingsTools => 'Drawing tools';

  @override
  String get drawingsGroupLines => 'Lines';

  @override
  String get drawingsGroupFib => 'Fibonacci';

  @override
  String get drawingsGroupZones => 'Zones';

  @override
  String get drawingsGroupPositions => 'Positions';

  @override
  String get drawingsGroupNotes => 'Annotations';

  @override
  String get drawingsToolTrend => 'Trend line';

  @override
  String get drawingsToolRay => 'Ray';

  @override
  String get drawingsToolExtended => 'Extended line';

  @override
  String get drawingsToolHline => 'Horizontal line';

  @override
  String get drawingsToolHray => 'Horizontal ray';

  @override
  String get drawingsToolVline => 'Vertical line';

  @override
  String get drawingsToolChannel => 'Parallel channel';

  @override
  String get drawingsToolFib => 'Fibonacci retracement';

  @override
  String get drawingsToolRect => 'Rectangle';

  @override
  String get drawingsToolLong => 'Long position';

  @override
  String get drawingsToolShort => 'Short position';

  @override
  String get drawingsToolText => 'Text';

  @override
  String get drawingsToolArrow => 'Arrow';

  @override
  String get drawingsToolNote => 'Note';

  @override
  String get drawingsToolBrush => 'Brush';

  @override
  String get drawingsMagnet => 'Magnet';

  @override
  String get drawingsUndo => 'Undo';

  @override
  String get drawingsRedo => 'Redo';

  @override
  String get drawingsStopDrawing => 'Stop drawing';

  @override
  String drawingsPlaceHint(String tool) {
    return 'Tap the chart or drag to place: $tool';
  }

  @override
  String get drawingsStyle => 'Style';

  @override
  String get drawingsLock => 'Lock';

  @override
  String get drawingsUnlock => 'Unlock';

  @override
  String get drawingsHide => 'Hide';

  @override
  String get drawingsDelete => 'Delete';

  @override
  String get drawingsEditText => 'Edit text';

  @override
  String get drawingsColor => 'Colour';

  @override
  String drawingsColorSlot(int n) {
    return 'Colour $n';
  }

  @override
  String get drawingsWidth => 'Width';

  @override
  String get drawingsDashed => 'Dashed';

  @override
  String get drawingsExtendLeft => 'Extend left';

  @override
  String get drawingsExtendRight => 'Extend right';

  @override
  String get drawingsMiddleLine => 'Middle line';

  @override
  String get drawingsLogLine => 'Straight on the log scale';

  @override
  String get drawingsTextSize => 'Size';

  @override
  String get drawingsTextSmall => 'Small';

  @override
  String get drawingsTextMedium => 'Medium';

  @override
  String get drawingsTextLarge => 'Large';

  @override
  String get drawingsFibLevels => 'Levels';

  @override
  String get drawingsTextTitle => 'Text label';

  @override
  String get drawingsNoteTitle => 'Note on the bar';

  @override
  String get drawingsTextHint => 'Write the label';

  @override
  String get drawingsNoteHint => 'Write a note';

  @override
  String get drawingsSave => 'Save';

  @override
  String get drawingsHideAll => 'Hide all drawings';

  @override
  String get drawingsShowAll => 'Show all drawings';

  @override
  String drawingsShowHidden(int count) {
    return 'Show hidden drawings ($count)';
  }

  @override
  String get drawingsSaveFailed =>
      'Couldn\'t save the drawing: showing what is saved';

  @override
  String get drawingsLoadFailed => 'Couldn\'t load the drawings';

  @override
  String get drawingsTake => 'Take';

  @override
  String get drawingsStop => 'Stop';

  @override
  String get drawingsRr => 'RR';

  @override
  String get drawingsOpen => 'Open';

  @override
  String get replayOpenFile => 'Open a .replay file';

  @override
  String get replayShare => 'Share the session';

  @override
  String get replayShareFirst => 'Share first';

  @override
  String get indicatorsTitle => 'Indicators';

  @override
  String get indicatorsOnChart => 'On the chart';

  @override
  String get indicatorsAvailable => 'Add to the chart';

  @override
  String get indicatorsNone => 'No indicators on the chart yet';

  @override
  String get indicatorsBuiltIn => 'Built-in';

  @override
  String get indicatorsCustom => 'Installed';

  @override
  String get indicatorsInstallFromFile => 'Install from file';

  @override
  String get indicatorsUninstall => 'Uninstall';

  @override
  String indicatorsUninstallConfirm(String name) {
    return 'Uninstall $name? It is removed from the chart too.';
  }

  @override
  String get indicatorsRemove => 'Remove from chart';

  @override
  String get indicatorsShow => 'Show';

  @override
  String get indicatorsHide => 'Hide';

  @override
  String get indicatorsSettings => 'Settings';

  @override
  String get indicatorsRepaints =>
      'Repaints: its past values may differ from what it showed live.';

  @override
  String get indicatorsFailedToLoad => 'Could not be loaded';

  @override
  String indicatorsComputeFailed(String error) {
    return 'This indicator failed on this chart: $error';
  }

  @override
  String get indicatorsLoadFailed => 'Indicators could not be loaded';

  @override
  String indicatorsInstallTitle(String name) {
    return 'Install $name?';
  }

  @override
  String indicatorsInstallBody(String version) {
    return 'Version $version. It runs in a sandbox: it only sees the chart\'s candles and cannot use the network or your files.';
  }

  @override
  String indicatorsReplaces(String version) {
    return 'Replaces the installed version $version.';
  }

  @override
  String get indicatorsInstall => 'Install';

  @override
  String indicatorsInstalled(String name) {
    return '$name installed';
  }

  @override
  String indicatorsNotValid(String reason) {
    return 'This file is not a valid indicator: $reason';
  }

  @override
  String get indicatorsFileError => 'The file could not be read.';

  @override
  String get indicatorsSaveFailed => 'The change could not be saved.';

  @override
  String get indicatorsParameters => 'Parameters';

  @override
  String get indicatorsColors => 'Colours';

  @override
  String indicatorsColorSlot(int slot) {
    return 'Colour $slot';
  }

  @override
  String indicatorsOutOfRange(String min, String max) {
    return 'Enter a value from $min to $max';
  }

  @override
  String get indicatorsInvalidValue => 'Enter a valid value';

  @override
  String get indicatorsReset => 'Reset to defaults';

  @override
  String get indicatorsApply => 'Apply';
}
