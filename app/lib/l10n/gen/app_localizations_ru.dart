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

  @override
  String get alertsNew => 'Новый алерт';

  @override
  String get alertsEmptyTitle => 'Алертов пока нет';

  @override
  String get alertsEmptyMessage =>
      'Получите уведомление, когда пара достигнет цены.';

  @override
  String get alertsActive => 'Активные';

  @override
  String get alertsTriggered => 'Сработавшие';

  @override
  String get alertsDirectionAbove => 'Выше';

  @override
  String get alertsDirectionBelow => 'Ниже';

  @override
  String get alertsDirectionCross => 'В любую сторону';

  @override
  String get alertsLine => 'Алерт по линии';

  @override
  String get alertsPair => 'Пара';

  @override
  String get alertsPrice => 'Цена';

  @override
  String get alertsDirection => 'Направление';

  @override
  String get alertsCreate => 'Создать';

  @override
  String get alertsCancel => 'Отмена';

  @override
  String get alertsOpenChart => 'Открыть график';

  @override
  String get alertsRearm => 'Включить снова';

  @override
  String get alertsDelete => 'Удалить';

  @override
  String get alertsDeleted => 'Алерт удалён';

  @override
  String get alertsMenu => 'Действия с алертом';

  @override
  String get alertsInvalidPair => 'Введите пару, например BTCUSDT';

  @override
  String get alertsInvalidPrice => 'Введите цену больше нуля, например 42000.5';

  @override
  String get alertsErrorRefused => 'Алерт отклонён. Проверьте пару и цену.';

  @override
  String get alertsErrorModuleOff =>
      'Источник данных этой пары выключен в настройках.';

  @override
  String get alertsErrorGeneric =>
      'Не удалось обработать алерт. Попробуйте ещё раз.';

  @override
  String get alertsBackgroundNote =>
      'Алерты проверяются, пока Sandchart работает, в том числе в фоне, пока система не закроет приложение.';

  @override
  String alertsFiredAt(String price, String time) {
    return 'Сработал на $price · $time';
  }

  @override
  String alertsNotifyAbove(String symbol, String price) {
    return '$symbol вырос до $price';
  }

  @override
  String alertsNotifyBelow(String symbol, String price) {
    return '$symbol упал до $price';
  }

  @override
  String alertsNotifyCross(String symbol, String price) {
    return '$symbol пересёк $price';
  }

  @override
  String get alertsNotifyBody => 'Нажмите, чтобы открыть график.';

  @override
  String get chartSearchPairs => 'Искать пары';

  @override
  String get chartTimeframe => 'Таймфрейм';

  @override
  String get chartLoadFailed => 'Не удалось загрузить график';

  @override
  String get chartErrorProvider =>
      'Биржа не ответила. Проверьте подключение и попробуйте снова.';

  @override
  String get chartErrorStorage => 'Ошибка локальной базы данных.';

  @override
  String get chartErrorUnknownPair =>
      'Эта пара или таймфрейм неизвестны. Выберите другие.';

  @override
  String get chartErrorOther => 'Произошла непредвиденная ошибка.';

  @override
  String get chartNoCandles => 'Для этой пары пока нет свечей';

  @override
  String get chartCachedWarning =>
      'Биржа недоступна: показаны сохранённые свечи';

  @override
  String chartModuleOff(String module) {
    return 'Модуль $module выключен: показаны сохранённые свечи';
  }

  @override
  String get chartReconnecting => 'Переподключение…';

  @override
  String get chartLoadingOlder => 'Загрузка старых свечей';

  @override
  String get chartSetAlert => 'Создать оповещение здесь';

  @override
  String get replayOpenFromChart => 'Повтор';

  @override
  String replayTitle(String name, String timeframe) {
    return 'Повтор · $name · $timeframe';
  }

  @override
  String replayStepsOf(String base) {
    return 'шаг $base';
  }

  @override
  String get replayNewStart => 'Новый старт';

  @override
  String get replayLeaveTitle => 'Выйти из повтора?';

  @override
  String get replayLeaveBody => 'Сделки этой сессии будут потеряны.';

  @override
  String get replayStay => 'Остаться';

  @override
  String get replayLeave => 'Выйти';

  @override
  String replayOrdersCancelled(String ids) {
    return 'Ордера $ids отменены сессией';
  }

  @override
  String get replayCaughtUp =>
      'Повтор дошёл до реального времени: тест завершён';

  @override
  String get replayAtEnd => 'Больше нет баров для повтора';

  @override
  String get replayNewerFailed =>
      'Не удалось загрузить новые бары; следующий шаг попробует снова';

  @override
  String get replayPickHint => 'Удерживайте бар, чтобы выбрать начало повтора';

  @override
  String get replayStartHere => 'Начать здесь';

  @override
  String get replayRandomStart => 'Случайно';

  @override
  String get replayPickDate => 'Выбрать дату';

  @override
  String get replayBuy => 'Купить';

  @override
  String get replaySell => 'Продать';

  @override
  String get replayClosePosition => 'Закрыть';

  @override
  String get replayPlay => 'Пуск';

  @override
  String get replayPause => 'Пауза';

  @override
  String get replayStep => 'Следующий бар';

  @override
  String replaySpeed(int speed) {
    return '$speed×';
  }

  @override
  String replaySpeedLabel(int speed) {
    return 'Скорость: $speed бар/с';
  }

  @override
  String get replaySkipToExit => 'Перейти к выходу из сделки';

  @override
  String get replayLong => 'Лонг';

  @override
  String get replayShort => 'Шорт';

  @override
  String replayResultsLine(int count, int winRate, String totalR, String pnl) {
    return 'Сделок: $count · $winRate% прибыльных · $totalR · $pnl';
  }
}
