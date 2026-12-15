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
}
