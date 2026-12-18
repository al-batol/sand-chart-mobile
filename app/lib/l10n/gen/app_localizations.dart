import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ru.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ru'),
  ];

  /// App name, shown by the OS task switcher.
  ///
  /// In en, this message translates to:
  /// **'Sandchart'**
  String get appTitle;

  /// Bottom bar / rail destination: the chart tab.
  ///
  /// In en, this message translates to:
  /// **'Chart'**
  String get navChart;

  /// Bottom bar / rail destination: the watchlist tab.
  ///
  /// In en, this message translates to:
  /// **'Watchlist'**
  String get navWatchlist;

  /// Bottom bar / rail destination: the alerts tab.
  ///
  /// In en, this message translates to:
  /// **'Alerts'**
  String get navAlerts;

  /// Bottom bar / rail destination: the settings tab.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// Title of the shared error view.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get commonErrorTitle;

  /// Button that repeats a failed action.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get commonRetry;

  /// Placeholder for a screen a later milestone builds.
  ///
  /// In en, this message translates to:
  /// **'Arrives in {milestone}'**
  String commonComingSoon(String milestone);

  /// Settings page title.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// Settings entry and page title: data modules and the hosts they contact.
  ///
  /// In en, this message translates to:
  /// **'Modules and hosts'**
  String get settingsModules;

  /// Settings entry and page title: versions and licence.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get settingsAbout;

  /// First row of the About page.
  ///
  /// In en, this message translates to:
  /// **'Sandchart mobile'**
  String get aboutAppName;

  /// About row: version of the Rust bridge.
  ///
  /// In en, this message translates to:
  /// **'Bridge'**
  String get aboutBridge;

  /// About row: commit of the Sandchart core.
  ///
  /// In en, this message translates to:
  /// **'Sandchart core'**
  String get aboutCore;

  /// About row: the licence of the app.
  ///
  /// In en, this message translates to:
  /// **'Licence'**
  String get aboutLicence;

  /// Search page title and the chart's search button tooltip.
  ///
  /// In en, this message translates to:
  /// **'Search pairs'**
  String get marketSearchTitle;

  /// Hint in the pair search field.
  ///
  /// In en, this message translates to:
  /// **'Symbol, for example BTCUSDT'**
  String get marketSearchHint;

  /// Search page before anything is typed.
  ///
  /// In en, this message translates to:
  /// **'Type a symbol to find a pair'**
  String get marketSearchPrompt;

  /// Button that clears the search field.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get marketSearchClear;

  /// Shown while the pair list downloads from the exchange.
  ///
  /// In en, this message translates to:
  /// **'Updating the pair list…'**
  String get marketSearchSyncing;

  /// Shown when the pair list download failed.
  ///
  /// In en, this message translates to:
  /// **'The pair list could not be updated. Showing saved pairs.'**
  String get marketSearchSyncFailed;

  /// Watchlist page title and pane header.
  ///
  /// In en, this message translates to:
  /// **'Watchlist'**
  String get marketWatchlistTitle;

  /// Watchlist with no pairs: title.
  ///
  /// In en, this message translates to:
  /// **'Your watchlist is empty'**
  String get marketWatchlistEmptyTitle;

  /// Watchlist with no pairs: explanation.
  ///
  /// In en, this message translates to:
  /// **'Add pairs to follow their price and 24 h change.'**
  String get marketWatchlistEmptyMessage;

  /// Button that opens search to add pairs to the watchlist.
  ///
  /// In en, this message translates to:
  /// **'Add pairs'**
  String get marketAddPairs;

  /// Star button on a search result that is not in the watchlist.
  ///
  /// In en, this message translates to:
  /// **'Add to watchlist'**
  String get marketAddToWatchlist;

  /// Star button or swipe action on a pair in the watchlist.
  ///
  /// In en, this message translates to:
  /// **'Remove from watchlist'**
  String get marketRemoveFromWatchlist;

  /// Tooltip of the drag handle of a watchlist row.
  ///
  /// In en, this message translates to:
  /// **'Drag to reorder'**
  String get marketReorder;

  /// Shown when watchlist quotes failed to load.
  ///
  /// In en, this message translates to:
  /// **'Prices could not be updated'**
  String get marketQuotesFailed;

  /// Shown when adding, removing or moving a pair failed.
  ///
  /// In en, this message translates to:
  /// **'The watchlist could not be saved'**
  String get marketEditFailed;

  /// Watchlist row of a pair without a quote (screen readers).
  ///
  /// In en, this message translates to:
  /// **'No price'**
  String get marketNoPrice;

  /// Error: the data provider failed.
  ///
  /// In en, this message translates to:
  /// **'The exchange could not be reached. Check your connection.'**
  String get marketErrorProvider;

  /// Error: the module of the pair is off.
  ///
  /// In en, this message translates to:
  /// **'This data source is turned off in Settings.'**
  String get marketErrorModuleOff;

  /// Error: the local database failed.
  ///
  /// In en, this message translates to:
  /// **'Saved data could not be read.'**
  String get marketErrorStorage;

  /// Search with no result.
  ///
  /// In en, this message translates to:
  /// **'No pairs match \"{query}\"'**
  String marketSearchNoResults(String query);

  /// Settings section header: theme, candle colours, language.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsAppearance;

  /// Setting title: dark or light theme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get settingsTheme;

  /// Theme choice.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get settingsThemeDark;

  /// Theme choice.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get settingsThemeLight;

  /// Setting title: colour preset of rising and falling candles.
  ///
  /// In en, this message translates to:
  /// **'Candle colours'**
  String get settingsCandles;

  /// Candle colour preset: black and grey.
  ///
  /// In en, this message translates to:
  /// **'Mono'**
  String get settingsCandlesMono;

  /// Candle colour preset: green and red.
  ///
  /// In en, this message translates to:
  /// **'Classic'**
  String get settingsCandlesClassic;

  /// Candle colour preset: blue and orange.
  ///
  /// In en, this message translates to:
  /// **'Colour-blind safe'**
  String get settingsCandlesSafe;

  /// Setting title: app language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// Language choice: follow the device language.
  ///
  /// In en, this message translates to:
  /// **'Device'**
  String get settingsLanguageAuto;

  /// Subtitle of the modules entry in settings.
  ///
  /// In en, this message translates to:
  /// **'Data sources and the hosts they contact'**
  String get settingsModulesHint;

  /// Snack bar when the engine refused or failed to store a setting.
  ///
  /// In en, this message translates to:
  /// **'The setting could not be saved'**
  String get settingsSaveFailed;

  /// Dialog button that closes without doing anything.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// Explanation at the top of the modules page.
  ///
  /// In en, this message translates to:
  /// **'Each module is a data source. A module that is off contacts none of its hosts; its cached data stays until you clear it.'**
  String get modulesIntro;

  /// Subtitle of a module the user cannot turn off.
  ///
  /// In en, this message translates to:
  /// **'Always on'**
  String get modulesAlwaysOn;

  /// Subtitle of a module: how many candles it keeps offline.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No cached candles} =1{1 cached candle} other{{count} cached candles}}'**
  String modulesCachedCandles(int count);

  /// Button that deletes a module's cached candles.
  ///
  /// In en, this message translates to:
  /// **'Clear cached data'**
  String get modulesClearData;

  /// Hint under the disabled clear button.
  ///
  /// In en, this message translates to:
  /// **'Turn the module off to clear its data.'**
  String get modulesClearNeedsOff;

  /// Confirmation dialog title.
  ///
  /// In en, this message translates to:
  /// **'Clear {module} data?'**
  String modulesClearTitle(String module);

  /// Confirmation dialog body.
  ///
  /// In en, this message translates to:
  /// **'Cached candles are deleted. Pairs, watchlist, drawings and alerts stay.'**
  String get modulesClearBody;

  /// Snack bar after clearing a module's data.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Nothing to clear} =1{1 candle deleted} other{{count} candles deleted}}'**
  String modulesCleared(int count);

  /// Snack bar when switching or clearing a module failed.
  ///
  /// In en, this message translates to:
  /// **'The module could not be changed'**
  String get modulesActionFailed;

  /// Name of the Binance module.
  ///
  /// In en, this message translates to:
  /// **'Binance spot'**
  String get moduleBinance;

  /// Name of the update-check module.
  ///
  /// In en, this message translates to:
  /// **'App updates'**
  String get moduleUpdates;

  /// What a host is contacted for.
  ///
  /// In en, this message translates to:
  /// **'Market data'**
  String get hostPurposeMarketData;

  /// What a host is contacted for.
  ///
  /// In en, this message translates to:
  /// **'Live candles'**
  String get hostPurposeLiveCandles;

  /// What a host is contacted for.
  ///
  /// In en, this message translates to:
  /// **'Update check'**
  String get hostPurposeUpdateCheck;

  /// What a host is contacted for.
  ///
  /// In en, this message translates to:
  /// **'Update download'**
  String get hostPurposeUpdateFile;

  /// When a host is contacted: whenever the module is on.
  ///
  /// In en, this message translates to:
  /// **'primary'**
  String get hostRolePrimary;

  /// When a host is contacted: when the primary does not work.
  ///
  /// In en, this message translates to:
  /// **'fallback'**
  String get hostRoleFallback;

  /// When a host is contacted: only when the user asks.
  ///
  /// In en, this message translates to:
  /// **'on request'**
  String get hostRoleOnDemand;

  /// Button and sheet title: create an alert.
  ///
  /// In en, this message translates to:
  /// **'New alert'**
  String get alertsNew;

  /// Alerts page when there are none.
  ///
  /// In en, this message translates to:
  /// **'No alerts yet'**
  String get alertsEmptyTitle;

  /// Alerts page when there are none, under the title.
  ///
  /// In en, this message translates to:
  /// **'Get a notification when a pair reaches a price.'**
  String get alertsEmptyMessage;

  /// Section of alerts that have not fired.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get alertsActive;

  /// Section of alerts that fired.
  ///
  /// In en, this message translates to:
  /// **'Triggered'**
  String get alertsTriggered;

  /// Direction: fires when the price rises to the level.
  ///
  /// In en, this message translates to:
  /// **'Above'**
  String get alertsDirectionAbove;

  /// Direction: fires when the price falls to the level.
  ///
  /// In en, this message translates to:
  /// **'Below'**
  String get alertsDirectionBelow;

  /// Direction: fires when the price crosses the level either way.
  ///
  /// In en, this message translates to:
  /// **'Either way'**
  String get alertsDirectionCross;

  /// An alert that follows a line drawing instead of a fixed price.
  ///
  /// In en, this message translates to:
  /// **'Line alert'**
  String get alertsLine;

  /// Create sheet: the pair field label.
  ///
  /// In en, this message translates to:
  /// **'Pair'**
  String get alertsPair;

  /// Create sheet: the price field label.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get alertsPrice;

  /// Create sheet: label of the direction choice.
  ///
  /// In en, this message translates to:
  /// **'Direction'**
  String get alertsDirection;

  /// Create sheet: confirm button.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get alertsCreate;

  /// Create sheet: cancel button.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get alertsCancel;

  /// Alert menu: open the chart at the alert's level.
  ///
  /// In en, this message translates to:
  /// **'Open chart'**
  String get alertsOpenChart;

  /// Alert menu: arm a fired alert again.
  ///
  /// In en, this message translates to:
  /// **'Re-arm'**
  String get alertsRearm;

  /// Alert menu: delete the alert.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get alertsDelete;

  /// Snack bar after deleting an alert.
  ///
  /// In en, this message translates to:
  /// **'Alert deleted'**
  String get alertsDeleted;

  /// Accessibility label of the alert's menu button.
  ///
  /// In en, this message translates to:
  /// **'Alert actions'**
  String get alertsMenu;

  /// Create sheet: the pair is empty or malformed.
  ///
  /// In en, this message translates to:
  /// **'Enter a pair such as BTCUSDT'**
  String get alertsInvalidPair;

  /// Create sheet: the price is not a positive number.
  ///
  /// In en, this message translates to:
  /// **'Enter a price above zero, such as 42000.5'**
  String get alertsInvalidPrice;

  /// The engine refused an alert (unknown pair, too many alerts).
  ///
  /// In en, this message translates to:
  /// **'The alert was refused. Check the pair and the price.'**
  String get alertsErrorRefused;

  /// The data module of the pair is off.
  ///
  /// In en, this message translates to:
  /// **'This pair\'s data source is turned off in Settings.'**
  String get alertsErrorModuleOff;

  /// Any other alert error.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong with the alert. Try again.'**
  String get alertsErrorGeneric;

  /// Note on the alerts page about when alerts can fire.
  ///
  /// In en, this message translates to:
  /// **'Alerts are checked while Sandchart runs, also in the background until the system closes the app.'**
  String get alertsBackgroundNote;

  /// Subtitle of a triggered alert.
  ///
  /// In en, this message translates to:
  /// **'Fired at {price} · {time}'**
  String alertsFiredAt(String price, String time);

  /// Notification title: the price rose to the alert level.
  ///
  /// In en, this message translates to:
  /// **'{symbol} rose to {price}'**
  String alertsNotifyAbove(String symbol, String price);

  /// Notification title: the price fell to the alert level.
  ///
  /// In en, this message translates to:
  /// **'{symbol} fell to {price}'**
  String alertsNotifyBelow(String symbol, String price);

  /// Notification title: the price crossed the alert level.
  ///
  /// In en, this message translates to:
  /// **'{symbol} crossed {price}'**
  String alertsNotifyCross(String symbol, String price);

  /// Notification body of a fired alert.
  ///
  /// In en, this message translates to:
  /// **'Tap to open the chart.'**
  String get alertsNotifyBody;

  /// App bar button that opens pair search from the chart.
  ///
  /// In en, this message translates to:
  /// **'Search pairs'**
  String get chartSearchPairs;

  /// Label of the timeframe picker on the chart.
  ///
  /// In en, this message translates to:
  /// **'Timeframe'**
  String get chartTimeframe;

  /// Title when the chart's candles failed to load.
  ///
  /// In en, this message translates to:
  /// **'The chart could not be loaded'**
  String get chartLoadFailed;

  /// The exchange failed or refused the request.
  ///
  /// In en, this message translates to:
  /// **'The exchange did not answer. Check the connection and try again.'**
  String get chartErrorProvider;

  /// The on-device database failed.
  ///
  /// In en, this message translates to:
  /// **'The local database failed.'**
  String get chartErrorStorage;

  /// The engine refused the pair or timeframe.
  ///
  /// In en, this message translates to:
  /// **'This pair or timeframe is not known. Pick another one.'**
  String get chartErrorUnknownPair;

  /// Any other chart failure.
  ///
  /// In en, this message translates to:
  /// **'Something unexpected happened.'**
  String get chartErrorOther;

  /// Shown when a pair has no candles at all.
  ///
  /// In en, this message translates to:
  /// **'No candles for this pair yet'**
  String get chartNoCandles;

  /// Banner when the exchange failed and cached candles are shown.
  ///
  /// In en, this message translates to:
  /// **'Exchange unavailable: showing saved candles'**
  String get chartCachedWarning;

  /// Banner when the pair's data module is turned off.
  ///
  /// In en, this message translates to:
  /// **'The {module} module is off: showing saved candles'**
  String chartModuleOff(String module);

  /// Banner while the live stream reconnects.
  ///
  /// In en, this message translates to:
  /// **'Reconnecting…'**
  String get chartReconnecting;

  /// Accessibility label of the spinner while an older page loads.
  ///
  /// In en, this message translates to:
  /// **'Loading older candles'**
  String get chartLoadingOlder;

  /// Button over the chart crosshair that creates a price alert at the crosshair price.
  ///
  /// In en, this message translates to:
  /// **'Set alert here'**
  String get chartSetAlert;

  /// Chart app bar button that opens bar-by-bar replay of the pair.
  ///
  /// In en, this message translates to:
  /// **'Replay'**
  String get replayOpenFromChart;

  /// Replay screen title.
  ///
  /// In en, this message translates to:
  /// **'Replay · {name} · {timeframe}'**
  String replayTitle(String name, String timeframe);

  /// Title suffix when the chart timeframe is above the step timeframe.
  ///
  /// In en, this message translates to:
  /// **'steps {base}'**
  String replayStepsOf(String base);

  /// Button that ends the replay and picks a new start bar.
  ///
  /// In en, this message translates to:
  /// **'New start'**
  String get replayNewStart;

  /// Dialog title before leaving a replay with trades.
  ///
  /// In en, this message translates to:
  /// **'Leave the replay?'**
  String get replayLeaveTitle;

  /// Dialog text before leaving a replay with trades.
  ///
  /// In en, this message translates to:
  /// **'The trades of this session will be lost.'**
  String get replayLeaveBody;

  /// Dialog button: keep replaying.
  ///
  /// In en, this message translates to:
  /// **'Stay'**
  String get replayStay;

  /// Dialog button: leave and drop the session.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get replayLeave;

  /// Notice when the simulation cancelled pending orders by itself.
  ///
  /// In en, this message translates to:
  /// **'Orders {ids} were cancelled by the session'**
  String replayOrdersCancelled(String ids);

  /// Banner when the replay reached the newest data.
  ///
  /// In en, this message translates to:
  /// **'Caught up with real time: the backtest is finished'**
  String get replayCaughtUp;

  /// Banner when no bar is left to reveal.
  ///
  /// In en, this message translates to:
  /// **'No more bars to replay'**
  String get replayAtEnd;

  /// Banner when loading newer bars failed.
  ///
  /// In en, this message translates to:
  /// **'Newer bars could not be loaded; the next step tries again'**
  String get replayNewerFailed;

  /// Hint while picking the replay start.
  ///
  /// In en, this message translates to:
  /// **'Long-press a bar to choose where the replay starts'**
  String get replayPickHint;

  /// Button that starts the replay at the bar under the crosshair.
  ///
  /// In en, this message translates to:
  /// **'Start here'**
  String get replayStartHere;

  /// Button that starts the replay at a random bar.
  ///
  /// In en, this message translates to:
  /// **'Random'**
  String get replayRandomStart;

  /// Button that starts the replay at a picked date.
  ///
  /// In en, this message translates to:
  /// **'Pick a date'**
  String get replayPickDate;

  /// Quick market buy button; long-press opens the order ticket.
  ///
  /// In en, this message translates to:
  /// **'Buy'**
  String get replayBuy;

  /// Quick market sell button; long-press opens the order ticket.
  ///
  /// In en, this message translates to:
  /// **'Sell'**
  String get replaySell;

  /// Button that closes the whole position at the current bar.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get replayClosePosition;

  /// Tooltip: play the replay.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get replayPlay;

  /// Tooltip: pause the replay.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get replayPause;

  /// Tooltip: reveal one more bar.
  ///
  /// In en, this message translates to:
  /// **'Next bar'**
  String get replayStep;

  /// Play speed button text.
  ///
  /// In en, this message translates to:
  /// **'{speed}×'**
  String replaySpeed(int speed);

  /// Accessibility label of the speed button.
  ///
  /// In en, this message translates to:
  /// **'Speed: {speed} bars per second'**
  String replaySpeedLabel(int speed);

  /// Tooltip: step until the open trade exits.
  ///
  /// In en, this message translates to:
  /// **'Skip to the trade\'s exit'**
  String get replaySkipToExit;

  /// A long position.
  ///
  /// In en, this message translates to:
  /// **'Long'**
  String get replayLong;

  /// A short position.
  ///
  /// In en, this message translates to:
  /// **'Short'**
  String get replayShort;

  /// Results summary line.
  ///
  /// In en, this message translates to:
  /// **'{count} trades · {winRate}% won · {totalR} · {pnl}'**
  String replayResultsLine(int count, int winRate, String totalR, String pnl);

  /// Button that opens the order ticket.
  ///
  /// In en, this message translates to:
  /// **'Order ticket'**
  String get replayOrderTicket;

  /// Order ticket title.
  ///
  /// In en, this message translates to:
  /// **'New order · {name}'**
  String replayTicketTitle(String name);

  /// Order type: market.
  ///
  /// In en, this message translates to:
  /// **'Market'**
  String get replayMarket;

  /// Order type: limit.
  ///
  /// In en, this message translates to:
  /// **'Limit'**
  String get replayLimit;

  /// Order price field label.
  ///
  /// In en, this message translates to:
  /// **'Price, {quote}'**
  String replayTicketPrice(String quote);

  /// Order quantity field label.
  ///
  /// In en, this message translates to:
  /// **'Quantity, {base}'**
  String replayTicketQty(String base);

  /// Hint for a market order.
  ///
  /// In en, this message translates to:
  /// **'Fills at the close of the bar on screen: {price}'**
  String replayTicketMarketAt(String price);

  /// Stop loss field label.
  ///
  /// In en, this message translates to:
  /// **'Stop loss'**
  String get replayStop;

  /// Take profit field label.
  ///
  /// In en, this message translates to:
  /// **'Take profit'**
  String get replayTake;

  /// Order ticket error.
  ///
  /// In en, this message translates to:
  /// **'Enter a price above 0'**
  String get replayTicketBadPrice;

  /// Order ticket error.
  ///
  /// In en, this message translates to:
  /// **'Enter a quantity above 0'**
  String get replayTicketBadQty;

  /// Order ticket error.
  ///
  /// In en, this message translates to:
  /// **'The stop must be on the losing side of the entry'**
  String get replayTicketBadStop;

  /// Order ticket error.
  ///
  /// In en, this message translates to:
  /// **'The take must be on the winning side of the entry'**
  String get replayTicketBadTake;

  /// Order ticket error.
  ///
  /// In en, this message translates to:
  /// **'Not enough funds: {free} free'**
  String replayTicketNoFunds(String free);

  /// Order ticket error.
  ///
  /// In en, this message translates to:
  /// **'Above the position of {qty}'**
  String replayTicketAbovePosition(String qty);

  /// Order ticket summary.
  ///
  /// In en, this message translates to:
  /// **'Cost with fee: {cost} of {free} free'**
  String replayTicketCost(String cost, String free);

  /// Order ticket summary.
  ///
  /// In en, this message translates to:
  /// **'Risk to the stop: {risk} ({percent}% of the balance)'**
  String replayTicketRisk(String risk, String percent);

  /// Order ticket submit button for a buy.
  ///
  /// In en, this message translates to:
  /// **'Place buy order'**
  String get replayTicketPlaceBuy;

  /// Order ticket submit button for a sell.
  ///
  /// In en, this message translates to:
  /// **'Place sell order'**
  String get replayTicketPlaceSell;

  /// Trade panel heading.
  ///
  /// In en, this message translates to:
  /// **'Position'**
  String get replayPosition;

  /// Trade panel heading.
  ///
  /// In en, this message translates to:
  /// **'Pending orders'**
  String get replayPendingOrders;

  /// Trade panel heading.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get replayAccount;

  /// Trade panel heading.
  ///
  /// In en, this message translates to:
  /// **'Results'**
  String get replayResults;

  /// Trade panel heading.
  ///
  /// In en, this message translates to:
  /// **'Trades'**
  String get replayTrades;

  /// Trade panel text without trades.
  ///
  /// In en, this message translates to:
  /// **'No trades yet'**
  String get replayNoTrades;

  /// Label of the open position's P&L.
  ///
  /// In en, this message translates to:
  /// **'Unrealized'**
  String get replayUnrealized;

  /// Helper under the take field.
  ///
  /// In en, this message translates to:
  /// **'Empty removes the take'**
  String get replayTakeEmptyHint;

  /// Button that saves edited values.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get replayUpdateLevels;

  /// Dialog title.
  ///
  /// In en, this message translates to:
  /// **'Change order #{id}'**
  String replayModifyOrder(int id);

  /// Tooltip.
  ///
  /// In en, this message translates to:
  /// **'Cancel order'**
  String get replayCancelOrder;

  /// Account field label.
  ///
  /// In en, this message translates to:
  /// **'Starting balance, {quote}'**
  String replayBalance(String quote);

  /// Account field label.
  ///
  /// In en, this message translates to:
  /// **'Fee per fill, %'**
  String get replayFeePercent;

  /// Account hint.
  ///
  /// In en, this message translates to:
  /// **'Fixed once the first order is placed.'**
  String get replayAccountHint;

  /// Stat label.
  ///
  /// In en, this message translates to:
  /// **'Trades (won/lost)'**
  String get replayStatTrades;

  /// Stat label.
  ///
  /// In en, this message translates to:
  /// **'Win rate'**
  String get replayStatWinRate;

  /// Stat label.
  ///
  /// In en, this message translates to:
  /// **'Total R'**
  String get replayStatTotalR;

  /// Stat label.
  ///
  /// In en, this message translates to:
  /// **'Average R'**
  String get replayStatAverageR;

  /// Stat label.
  ///
  /// In en, this message translates to:
  /// **'Profit factor'**
  String get replayStatProfitFactor;

  /// Stat label.
  ///
  /// In en, this message translates to:
  /// **'Max drawdown, R'**
  String get replayStatMaxDrawdownR;

  /// Stat label.
  ///
  /// In en, this message translates to:
  /// **'Longest losing streak'**
  String get replayStatLosingStreak;

  /// Stat label.
  ///
  /// In en, this message translates to:
  /// **'Net P&L'**
  String get replayStatNetPnl;

  /// Stat label.
  ///
  /// In en, this message translates to:
  /// **'Fees'**
  String get replayStatFees;

  /// Stat label.
  ///
  /// In en, this message translates to:
  /// **'Return'**
  String get replayStatReturn;

  /// Stat label.
  ///
  /// In en, this message translates to:
  /// **'Balance'**
  String get replayStatBalance;

  /// Stat label.
  ///
  /// In en, this message translates to:
  /// **'Max drawdown'**
  String get replayStatMaxDrawdown;

  /// Trade exit reason.
  ///
  /// In en, this message translates to:
  /// **'take'**
  String get replayExitTake;

  /// Trade exit reason.
  ///
  /// In en, this message translates to:
  /// **'stop'**
  String get replayExitStop;

  /// Trade exit reason.
  ///
  /// In en, this message translates to:
  /// **'closed'**
  String get replayExitManual;

  /// Trade still open.
  ///
  /// In en, this message translates to:
  /// **'open'**
  String get replayExitOpen;

  /// Trade open when the replay caught up.
  ///
  /// In en, this message translates to:
  /// **'unfinished'**
  String get replayExitUnfinished;

  /// Button and sheet title that opens the drawing tools.
  ///
  /// In en, this message translates to:
  /// **'Drawing tools'**
  String get drawingsTools;

  /// Tool group: trend lines, levels, channels.
  ///
  /// In en, this message translates to:
  /// **'Lines'**
  String get drawingsGroupLines;

  /// Tool group: Fibonacci tools.
  ///
  /// In en, this message translates to:
  /// **'Fibonacci'**
  String get drawingsGroupFib;

  /// Tool group: rectangles.
  ///
  /// In en, this message translates to:
  /// **'Zones'**
  String get drawingsGroupZones;

  /// Tool group: long and short positions.
  ///
  /// In en, this message translates to:
  /// **'Positions'**
  String get drawingsGroupPositions;

  /// Tool group: text, arrows, notes, brush.
  ///
  /// In en, this message translates to:
  /// **'Annotations'**
  String get drawingsGroupNotes;

  /// Tool name.
  ///
  /// In en, this message translates to:
  /// **'Trend line'**
  String get drawingsToolTrend;

  /// Tool name: a trend line running on past its second point.
  ///
  /// In en, this message translates to:
  /// **'Ray'**
  String get drawingsToolRay;

  /// Tool name: a trend line running past both points.
  ///
  /// In en, this message translates to:
  /// **'Extended line'**
  String get drawingsToolExtended;

  /// Tool name.
  ///
  /// In en, this message translates to:
  /// **'Horizontal line'**
  String get drawingsToolHline;

  /// Tool name.
  ///
  /// In en, this message translates to:
  /// **'Horizontal ray'**
  String get drawingsToolHray;

  /// Tool name.
  ///
  /// In en, this message translates to:
  /// **'Vertical line'**
  String get drawingsToolVline;

  /// Tool name.
  ///
  /// In en, this message translates to:
  /// **'Parallel channel'**
  String get drawingsToolChannel;

  /// Tool name.
  ///
  /// In en, this message translates to:
  /// **'Fibonacci retracement'**
  String get drawingsToolFib;

  /// Tool name.
  ///
  /// In en, this message translates to:
  /// **'Rectangle'**
  String get drawingsToolRect;

  /// Tool name.
  ///
  /// In en, this message translates to:
  /// **'Long position'**
  String get drawingsToolLong;

  /// Tool name.
  ///
  /// In en, this message translates to:
  /// **'Short position'**
  String get drawingsToolShort;

  /// Tool name: a text label.
  ///
  /// In en, this message translates to:
  /// **'Text'**
  String get drawingsToolText;

  /// Tool name.
  ///
  /// In en, this message translates to:
  /// **'Arrow'**
  String get drawingsToolArrow;

  /// Tool name: a note on a bar.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get drawingsToolNote;

  /// Tool name: free-hand drawing.
  ///
  /// In en, this message translates to:
  /// **'Brush'**
  String get drawingsToolBrush;

  /// Toggle: snap points to the open, high, low or close of the bar.
  ///
  /// In en, this message translates to:
  /// **'Magnet'**
  String get drawingsMagnet;

  /// Undo the last drawing change.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get drawingsUndo;

  /// Redo the last undone drawing change.
  ///
  /// In en, this message translates to:
  /// **'Redo'**
  String get drawingsRedo;

  /// Puts the picked drawing tool down.
  ///
  /// In en, this message translates to:
  /// **'Stop drawing'**
  String get drawingsStopDrawing;

  /// Hint while a tool is picked.
  ///
  /// In en, this message translates to:
  /// **'Tap the chart or drag to place: {tool}'**
  String drawingsPlaceHint(String tool);

  /// Opens the style sheet of the selected drawing.
  ///
  /// In en, this message translates to:
  /// **'Style'**
  String get drawingsStyle;

  /// Locks the selected drawing so it cannot move.
  ///
  /// In en, this message translates to:
  /// **'Lock'**
  String get drawingsLock;

  /// Unlocks the selected drawing.
  ///
  /// In en, this message translates to:
  /// **'Unlock'**
  String get drawingsUnlock;

  /// Hides the selected drawing.
  ///
  /// In en, this message translates to:
  /// **'Hide'**
  String get drawingsHide;

  /// Deletes the selected drawing.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get drawingsDelete;

  /// Opens the editor of a text label or note.
  ///
  /// In en, this message translates to:
  /// **'Edit text'**
  String get drawingsEditText;

  /// Style sheet section.
  ///
  /// In en, this message translates to:
  /// **'Colour'**
  String get drawingsColor;

  /// Accessibility label of a palette swatch.
  ///
  /// In en, this message translates to:
  /// **'Colour {n}'**
  String drawingsColorSlot(int n);

  /// Style sheet section: line width.
  ///
  /// In en, this message translates to:
  /// **'Width'**
  String get drawingsWidth;

  /// Style option.
  ///
  /// In en, this message translates to:
  /// **'Dashed'**
  String get drawingsDashed;

  /// Style option of lines and channels.
  ///
  /// In en, this message translates to:
  /// **'Extend left'**
  String get drawingsExtendLeft;

  /// Style option of lines, channels, rectangles.
  ///
  /// In en, this message translates to:
  /// **'Extend right'**
  String get drawingsExtendRight;

  /// Style option of a channel.
  ///
  /// In en, this message translates to:
  /// **'Middle line'**
  String get drawingsMiddleLine;

  /// Style option of trend lines and channels.
  ///
  /// In en, this message translates to:
  /// **'Straight on the log scale'**
  String get drawingsLogLine;

  /// Style option of a text label.
  ///
  /// In en, this message translates to:
  /// **'Size'**
  String get drawingsTextSize;

  /// Text label size.
  ///
  /// In en, this message translates to:
  /// **'Small'**
  String get drawingsTextSmall;

  /// Text label size.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get drawingsTextMedium;

  /// Text label size.
  ///
  /// In en, this message translates to:
  /// **'Large'**
  String get drawingsTextLarge;

  /// Style section of a Fibonacci retracement.
  ///
  /// In en, this message translates to:
  /// **'Levels'**
  String get drawingsFibLevels;

  /// Title of the text label editor.
  ///
  /// In en, this message translates to:
  /// **'Text label'**
  String get drawingsTextTitle;

  /// Title of the note editor.
  ///
  /// In en, this message translates to:
  /// **'Note on the bar'**
  String get drawingsNoteTitle;

  /// Placeholder of the text label editor.
  ///
  /// In en, this message translates to:
  /// **'Write the label'**
  String get drawingsTextHint;

  /// Placeholder of the note editor.
  ///
  /// In en, this message translates to:
  /// **'Write a note'**
  String get drawingsNoteHint;

  /// Saves the text of a label or note.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get drawingsSave;

  /// Menu item.
  ///
  /// In en, this message translates to:
  /// **'Hide all drawings'**
  String get drawingsHideAll;

  /// Menu item.
  ///
  /// In en, this message translates to:
  /// **'Show all drawings'**
  String get drawingsShowAll;

  /// Menu item; count of drawings hidden one by one.
  ///
  /// In en, this message translates to:
  /// **'Show hidden drawings ({count})'**
  String drawingsShowHidden(int count);

  /// Banner when saving a drawing failed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save the drawing: showing what is saved'**
  String get drawingsSaveFailed;

  /// Banner when the drawings could not be loaded.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the drawings'**
  String get drawingsLoadFailed;

  /// Label on a position drawing: take profit.
  ///
  /// In en, this message translates to:
  /// **'Take'**
  String get drawingsTake;

  /// Label on a position drawing: stop loss.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get drawingsStop;

  /// Label on a position drawing: reward to risk.
  ///
  /// In en, this message translates to:
  /// **'RR'**
  String get drawingsRr;

  /// Badge of a position not yet stopped or taken.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get drawingsOpen;

  /// Tooltip: pick a .replay file (from this app or the desktop app) and open it.
  ///
  /// In en, this message translates to:
  /// **'Open a .replay file'**
  String get replayOpenFile;

  /// Tooltip: save or send the session as a .replay file.
  ///
  /// In en, this message translates to:
  /// **'Share the session'**
  String get replayShare;

  /// Leave dialog button: keep the session by sharing it as a .replay file.
  ///
  /// In en, this message translates to:
  /// **'Share first'**
  String get replayShareFirst;

  /// Title of the indicators sheet and the chart button that opens it.
  ///
  /// In en, this message translates to:
  /// **'Indicators'**
  String get indicatorsTitle;

  /// Section of the indicators sheet listing the chart's indicators.
  ///
  /// In en, this message translates to:
  /// **'On the chart'**
  String get indicatorsOnChart;

  /// Section of the indicators sheet listing indicators that can be added.
  ///
  /// In en, this message translates to:
  /// **'Add to the chart'**
  String get indicatorsAvailable;

  /// Shown when the chart has no indicators.
  ///
  /// In en, this message translates to:
  /// **'No indicators on the chart yet'**
  String get indicatorsNone;

  /// Label of an indicator that ships with the app.
  ///
  /// In en, this message translates to:
  /// **'Built-in'**
  String get indicatorsBuiltIn;

  /// Label of an indicator the user installed from a file.
  ///
  /// In en, this message translates to:
  /// **'Installed'**
  String get indicatorsCustom;

  /// Button that picks a .wasm indicator file from the device.
  ///
  /// In en, this message translates to:
  /// **'Install from file'**
  String get indicatorsInstallFromFile;

  /// Menu item that uninstalls an installed indicator.
  ///
  /// In en, this message translates to:
  /// **'Uninstall'**
  String get indicatorsUninstall;

  /// Confirmation before uninstalling an indicator.
  ///
  /// In en, this message translates to:
  /// **'Uninstall {name}? It is removed from the chart too.'**
  String indicatorsUninstallConfirm(String name);

  /// Button that removes an indicator from the chart.
  ///
  /// In en, this message translates to:
  /// **'Remove from chart'**
  String get indicatorsRemove;

  /// Button that shows a hidden indicator.
  ///
  /// In en, this message translates to:
  /// **'Show'**
  String get indicatorsShow;

  /// Button that hides an indicator without removing it.
  ///
  /// In en, this message translates to:
  /// **'Hide'**
  String get indicatorsHide;

  /// Button that opens an indicator's parameters and colours.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get indicatorsSettings;

  /// Warning on an indicator whose earlier values change when new bars arrive.
  ///
  /// In en, this message translates to:
  /// **'Repaints: its past values may differ from what it showed live.'**
  String get indicatorsRepaints;

  /// Section listing indicators the app failed to load.
  ///
  /// In en, this message translates to:
  /// **'Could not be loaded'**
  String get indicatorsFailedToLoad;

  /// Shown when an indicator's computation failed.
  ///
  /// In en, this message translates to:
  /// **'This indicator failed on this chart: {error}'**
  String indicatorsComputeFailed(String error);

  /// Shown when the indicator list failed to load.
  ///
  /// In en, this message translates to:
  /// **'Indicators could not be loaded'**
  String get indicatorsLoadFailed;

  /// Title of the dialog that confirms installing an indicator file.
  ///
  /// In en, this message translates to:
  /// **'Install {name}?'**
  String indicatorsInstallTitle(String name);

  /// Body of the install dialog.
  ///
  /// In en, this message translates to:
  /// **'Version {version}. It runs in a sandbox: it only sees the chart\'s candles and cannot use the network or your files.'**
  String indicatorsInstallBody(String version);

  /// Install dialog note when an older version is installed.
  ///
  /// In en, this message translates to:
  /// **'Replaces the installed version {version}.'**
  String indicatorsReplaces(String version);

  /// Button that installs the picked indicator file.
  ///
  /// In en, this message translates to:
  /// **'Install'**
  String get indicatorsInstall;

  /// Message after an indicator was installed.
  ///
  /// In en, this message translates to:
  /// **'{name} installed'**
  String indicatorsInstalled(String name);

  /// Shown when the picked file was refused.
  ///
  /// In en, this message translates to:
  /// **'This file is not a valid indicator: {reason}'**
  String indicatorsNotValid(String reason);

  /// Shown when reading the picked file failed.
  ///
  /// In en, this message translates to:
  /// **'The file could not be read.'**
  String get indicatorsFileError;

  /// Shown when storing the chart's indicators failed.
  ///
  /// In en, this message translates to:
  /// **'The change could not be saved.'**
  String get indicatorsSaveFailed;

  /// Section title in an indicator's settings.
  ///
  /// In en, this message translates to:
  /// **'Parameters'**
  String get indicatorsParameters;

  /// Section title for the series colours in an indicator's settings.
  ///
  /// In en, this message translates to:
  /// **'Colours'**
  String get indicatorsColors;

  /// Accessibility label of a colour swatch.
  ///
  /// In en, this message translates to:
  /// **'Colour {slot}'**
  String indicatorsColorSlot(int slot);

  /// Validation error for a parameter outside its range.
  ///
  /// In en, this message translates to:
  /// **'Enter a value from {min} to {max}'**
  String indicatorsOutOfRange(String min, String max);

  /// Validation error for a parameter that does not parse.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid value'**
  String get indicatorsInvalidValue;

  /// Button that restores an indicator's default parameters and colours.
  ///
  /// In en, this message translates to:
  /// **'Reset to defaults'**
  String get indicatorsReset;

  /// Button that saves an indicator's settings.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get indicatorsApply;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ru'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ru':
      return AppLocalizationsRu();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
