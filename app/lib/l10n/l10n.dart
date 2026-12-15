import 'package:flutter/widgets.dart';

import 'package:sandchart_mobile/l10n/gen/app_localizations.dart';

export 'package:sandchart_mobile/l10n/gen/app_localizations.dart';

/// `context.l10n.navChart`: every string the user sees comes from here.
///
/// Add a key to `arb/app_en.arb` (with an `@key` description) and to
/// `arb/app_ru.arb`, then run `flutter gen-l10n` in `app/` and commit the
/// generated files. Prefix keys with the feature: `chartLoadOlder`,
/// `alertsCreate`.
extension L10nContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}
