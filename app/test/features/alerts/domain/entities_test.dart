import 'package:flutter_test/flutter_test.dart';

import 'package:sandchart_mobile/features/alerts/domain/entities/decimal_price.dart';
import 'package:sandchart_mobile/features/alerts/domain/entities/price_alert.dart';

import '../fixtures.dart';

void main() {
  group('DecimalPrice.tryParse', () {
    test('reads whole and decimal prices as exact ticks', () {
      expect(DecimalPrice.tryParse('42000'), const DecimalPrice(42000, 0));
      expect(DecimalPrice.tryParse('42000.5'), const DecimalPrice(420005, 1));
      expect(DecimalPrice.tryParse(' 0,00012 '), const DecimalPrice(12, 5));
      expect(DecimalPrice.tryParse('1.'), const DecimalPrice(1, 0));
      expect(DecimalPrice.tryParse('0.10'), const DecimalPrice(10, 2));
    });

    test('keeps 2^53 - 1 and refuses more', () {
      expect(
        DecimalPrice.tryParse('9007199254740991'),
        const DecimalPrice(9007199254740991, 0),
      );
      expect(DecimalPrice.tryParse('9007199254740992'), isNull);
      expect(DecimalPrice.tryParse('90071992547409910'), isNull);
    });

    test('refuses zero, signs, letters and empty text', () {
      for (final text in ['', '0', '0.000', '-1', '+1', 'abc', '1.2.3', '.5']) {
        expect(DecimalPrice.tryParse(text), isNull, reason: text);
      }
    });

    test('refuses more than 18 decimals', () {
      expect(DecimalPrice.tryParse('0.${'0' * 18}1'), isNull);
      expect(
        DecimalPrice.tryParse('0.${'0' * 17}1'),
        const DecimalPrice(1, 18),
      );
    });
  });

  group('PriceAlert.level', () {
    test('is the trigger price once fired, else the alert price', () {
      expect(activeAlert.level, 4250012);
      expect(firedAlert.level, 311950);
    });

    test('is null for a line alert that has not fired', () {
      final line = PriceAlert(
        id: 'l1',
        instrument: btc,
        priceScale: 2,
        target: const LineTarget('d1'),
        direction: AlertDirection.cross,
        active: true,
        createdAt: DateTime.utc(2026),
      );
      expect(line.level, isNull);
    });
  });
}
