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
}
