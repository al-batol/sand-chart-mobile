import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:sandchart_mobile/core/theme/app_theme.dart';
import 'package:sandchart_mobile/l10n/l10n.dart';

/// Pumps `child` inside a themed MaterialApp at a given window `size`.
extension PumpApp on WidgetTester {
  Future<void> pumpThemed(
    Widget child, {
    Brightness brightness = Brightness.dark,
    Size size = const Size(390, 844), // a typical phone, portrait
    Locale locale = const Locale('en'),
  }) async {
    view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(view.reset);
    await pumpWidget(
      MaterialApp(
        theme: brightness == Brightness.dark
            ? AppTheme.dark()
            : AppTheme.light(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: locale,
        home: child,
      ),
    );
  }
}
