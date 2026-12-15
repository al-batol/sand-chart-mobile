import 'package:flutter_test/flutter_test.dart';

import 'package:sandchart_mobile/features/alerts/data/notifications/local_alert_notifier.dart';
import 'package:sandchart_mobile/features/alerts/domain/entities/alert_tap.dart';
import 'package:sandchart_mobile/features/chart/domain/entities/instrument.dart';

import '../fixtures.dart';

void main() {
  test('the payload carries the chart and level of the alert', () {
    final payload = LocalAlertNotifier.encodePayload(firedAlert);
    expect(
      LocalAlertNotifier.decodePayload(payload),
      const AlertTap(
        instrument: InstrumentId.binance('ETHUSDT'),
        priceScale: 2,
        level: 311950,
      ),
    );
  });

  test('a foreign or broken payload is ignored', () {
    expect(LocalAlertNotifier.decodePayload(null), isNull);
    expect(LocalAlertNotifier.decodePayload('not json'), isNull);
    expect(LocalAlertNotifier.decodePayload('{"symbol": 1}'), isNull);
  });

  test('notification ids are stable, positive 31-bit numbers', () {
    final id = LocalAlertNotifier.notificationId('a1');
    expect(id, LocalAlertNotifier.notificationId('a1'));
    expect(id, isNot(LocalAlertNotifier.notificationId('a2')));
    expect(id, inInclusiveRange(0, 0x7fffffff));
    // FNV-1a of "a" is 0xe40c292c, masked to 31 bits.
    expect(LocalAlertNotifier.notificationId('a'), 0xe40c292c & 0x7fffffff);
  });
}
