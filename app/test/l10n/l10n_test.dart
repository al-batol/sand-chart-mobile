import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sandchart_mobile/core/widgets/status_views.dart';
import 'package:sandchart_mobile/l10n/l10n.dart';

import '../helpers/pump_app.dart';

Map<String, dynamic> _arb(String locale) =>
    jsonDecode(File('lib/l10n/arb/app_$locale.arb').readAsStringSync())
        as Map<String, dynamic>;

Set<String> _messages(Map<String, dynamic> arb) =>
    arb.keys.where((k) => !k.startsWith('@')).toSet();

void main() {
  final en = _arb('en');

  test('every locale has exactly the English keys', () {
    for (final locale in AppLocalizations.supportedLocales) {
      final keys = _messages(_arb(locale.languageCode));
      expect(
        keys,
        _messages(en),
        reason: 'app_${locale.languageCode}.arb is out of step with app_en',
      );
    }
  });

  test('every English message has a description for translators', () {
    for (final key in _messages(en)) {
      final meta = en['@$key'] as Map<String, dynamic>?;
      expect(meta?['description'], isA<String>(), reason: '@$key');
    }
  });

  test('placeholders survive translation', () {
    final placeholder = RegExp(r'\{(\w+)');
    for (final locale in AppLocalizations.supportedLocales) {
      final arb = _arb(locale.languageCode);
      for (final key in _messages(en)) {
        final want = placeholder
            .allMatches(en[key] as String)
            .map((m) => m[1])
            .toSet();
        final got = placeholder
            .allMatches(arb[key] as String)
            .map((m) => m[1])
            .toSet();
        expect(got, want, reason: '${locale.languageCode}: $key');
      }
    }
  });

  testWidgets('English and Russian strings reach the widgets', (tester) async {
    await tester.pumpThemed(const ErrorView(message: 'x', onRetry: _noop));
    expect(find.text('Try again'), findsOneWidget);

    await tester.pumpThemed(
      const ErrorView(message: 'x', onRetry: _noop),
      locale: const Locale('ru'),
    );
    await tester.pumpAndSettle();
    expect(find.text('Повторить'), findsOneWidget);
  });
}

void _noop() {}
