// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get appTitle => 'Sandchart';

  @override
  String get navChart => 'График';

  @override
  String get navWatchlist => 'Избранное';

  @override
  String get navAlerts => 'Алерты';

  @override
  String get navSettings => 'Настройки';

  @override
  String get commonErrorTitle => 'Что-то пошло не так';

  @override
  String get commonRetry => 'Повторить';

  @override
  String commonComingSoon(String milestone) {
    return 'Появится в $milestone';
  }

  @override
  String get settingsTitle => 'Настройки';

  @override
  String get settingsModules => 'Модули и хосты';

  @override
  String get settingsAbout => 'О приложении';

  @override
  String get aboutAppName => 'Sandchart mobile';

  @override
  String get aboutBridge => 'Мост';

  @override
  String get aboutCore => 'Ядро Sandchart';

  @override
  String get aboutLicence => 'Лицензия';

  @override
  String get marketSearchTitle => 'Поиск пар';

  @override
  String get marketSearchHint => 'Символ, например BTCUSDT';

  @override
  String get marketSearchPrompt => 'Введите символ, чтобы найти пару';

  @override
  String get marketSearchClear => 'Очистить';

  @override
  String get marketSearchSyncing => 'Обновление списка пар…';

  @override
  String get marketSearchSyncFailed =>
      'Не удалось обновить список пар. Показаны сохранённые пары.';

  @override
  String get marketWatchlistTitle => 'Список наблюдения';

  @override
  String get marketWatchlistEmptyTitle => 'Список наблюдения пуст';

  @override
  String get marketWatchlistEmptyMessage =>
      'Добавьте пары, чтобы следить за ценой и изменением за 24 ч.';

  @override
  String get marketAddPairs => 'Добавить пары';

  @override
  String get marketAddToWatchlist => 'Добавить в список наблюдения';

  @override
  String get marketRemoveFromWatchlist => 'Удалить из списка наблюдения';

  @override
  String get marketReorder => 'Перетащите, чтобы изменить порядок';

  @override
  String get marketQuotesFailed => 'Не удалось обновить цены';

  @override
  String get marketEditFailed => 'Не удалось сохранить список наблюдения';

  @override
  String get marketNoPrice => 'Нет цены';

  @override
  String get marketErrorProvider => 'Биржа недоступна. Проверьте подключение.';

  @override
  String get marketErrorModuleOff =>
      'Этот источник данных отключён в настройках.';

  @override
  String get marketErrorStorage => 'Не удалось прочитать сохранённые данные.';

  @override
  String marketSearchNoResults(String query) {
    return 'Нет пар по запросу «$query»';
  }

  @override
  String get settingsAppearance => 'Оформление';

  @override
  String get settingsTheme => 'Тема';

  @override
  String get settingsThemeDark => 'Тёмная';

  @override
  String get settingsThemeLight => 'Светлая';

  @override
  String get settingsCandles => 'Цвета свечей';

  @override
  String get settingsCandlesMono => 'Монохром';

  @override
  String get settingsCandlesClassic => 'Классика';

  @override
  String get settingsCandlesSafe => 'Для дальтоников';

  @override
  String get settingsLanguage => 'Язык';

  @override
  String get settingsLanguageAuto => 'Как на устройстве';

  @override
  String get settingsModulesHint =>
      'Источники данных и хосты, к которым они обращаются';

  @override
  String get settingsSaveFailed => 'Не удалось сохранить настройку';

  @override
  String get commonCancel => 'Отмена';

  @override
  String get modulesIntro =>
      'Каждый модуль — источник данных. Выключенный модуль не обращается ни к одному из своих хостов; его кэш остаётся, пока вы его не очистите.';

  @override
  String get modulesAlwaysOn => 'Всегда включён';

  @override
  String modulesCachedCandles(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString свечи в кэше',
      many: '$countString свечей в кэше',
      few: '$countString свечи в кэше',
      one: '$countString свеча в кэше',
      zero: 'Нет свечей в кэше',
    );
    return '$_temp0';
  }

  @override
  String get modulesClearData => 'Очистить кэш';

  @override
  String get modulesClearNeedsOff =>
      'Выключите модуль, чтобы очистить его данные.';

  @override
  String modulesClearTitle(String module) {
    return 'Очистить данные $module?';
  }

  @override
  String get modulesClearBody =>
      'Свечи из кэша будут удалены. Пары, избранное, рисунки и алерты останутся.';

  @override
  String modulesCleared(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Удалено $countString свечи',
      many: 'Удалено $countString свечей',
      few: 'Удалено $countString свечи',
      one: 'Удалена $countString свеча',
      zero: 'Нечего очищать',
    );
    return '$_temp0';
  }

  @override
  String get modulesActionFailed => 'Не удалось изменить модуль';

  @override
  String get moduleBinance => 'Binance спот';

  @override
  String get moduleUpdates => 'Обновления приложения';

  @override
  String get hostPurposeMarketData => 'Рыночные данные';

  @override
  String get hostPurposeLiveCandles => 'Свечи в реальном времени';

  @override
  String get hostPurposeUpdateCheck => 'Проверка обновлений';

  @override
  String get hostPurposeUpdateFile => 'Загрузка обновления';

  @override
  String get hostRolePrimary => 'основной';

  @override
  String get hostRoleFallback => 'запасной';

  @override
  String get hostRoleOnDemand => 'по запросу';
}
