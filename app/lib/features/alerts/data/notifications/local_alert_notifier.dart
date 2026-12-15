import 'dart:async';
import 'dart:convert';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import 'package:sandchart_mobile/core/error/failures.dart';
import 'package:sandchart_mobile/features/alerts/domain/entities/alert_tap.dart';
import 'package:sandchart_mobile/features/alerts/domain/entities/price_alert.dart';
import 'package:sandchart_mobile/features/alerts/domain/repositories/alert_notifier.dart';
import 'package:sandchart_mobile/features/chart/domain/entities/instrument.dart';

/// [AlertNotifier] on `flutter_local_notifications`. The plugin is set up on
/// first use, so the permission prompt appears with the first alert, not at
/// start-up (Darwin settings ask for nothing at init).
@LazySingleton(as: AlertNotifier)
class LocalAlertNotifier implements AlertNotifier {
  LocalAlertNotifier() : this.withPlugin(FlutterLocalNotificationsPlugin());

  LocalAlertNotifier.withPlugin(this._plugin);

  final FlutterLocalNotificationsPlugin _plugin;
  late final StreamController<AlertTap> _taps = StreamController.broadcast(
    onListen: _flushLaunchTap,
  );
  Future<void>? _ready;
  AlertTap? _launchTap;

  static const String channelId = 'alerts';
  static const String channelName = 'Price alerts';

  @override
  Stream<AlertTap> get taps {
    unawaited(_ensureReady());
    return _taps.stream;
  }

  @override
  Future<Either<Failure, bool>> requestPermission() => _guard(() async {
    await _ensureReady();
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    if (android != null) {
      return await android.requestNotificationsPermission() ?? false;
    }
    final ios = _plugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >();
    if (ios != null) {
      return await ios.requestPermissions(alert: true, sound: true) ?? false;
    }
    return true; // no permission model on this platform
  });

  @override
  Future<Either<Failure, Unit>> show(
    PriceAlert alert, {
    required String title,
    required String body,
  }) => _guard(() async {
    await _ensureReady();
    await _plugin.show(
      id: notificationId(alert.id),
      title: title,
      body: body,
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          channelId,
          channelName,
          importance: Importance.high,
          priority: Priority.high,
          category: AndroidNotificationCategory.reminder,
        ),
        iOS: DarwinNotificationDetails(presentSound: true),
      ),
      payload: encodePayload(alert),
    );
    return unit;
  });

  Future<void> _ensureReady() => _ready ??= _init();

  Future<void> _init() async {
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
      onDidReceiveNotificationResponse: (response) {
        final tap = decodePayload(response.payload);
        if (tap != null) _taps.add(tap);
      },
    );
    final launch = await _plugin.getNotificationAppLaunchDetails();
    if (launch?.didNotificationLaunchApp ?? false) {
      _launchTap = decodePayload(launch!.notificationResponse?.payload);
      if (_taps.hasListener) _flushLaunchTap();
    }
  }

  void _flushLaunchTap() {
    final tap = _launchTap;
    if (tap == null) return;
    _launchTap = null;
    _taps.add(tap);
  }

  /// A stable 31-bit id per alert, so a re-fired alert replaces its old
  /// notification instead of stacking.
  static int notificationId(String alertId) {
    var h = 0x811c9dc5; // FNV-1a
    for (final unit in utf8.encode(alertId)) {
      h = ((h ^ unit) * 0x01000193) & 0xffffffff;
    }
    return h & 0x7fffffff;
  }

  static String encodePayload(PriceAlert alert) => jsonEncode({
    'source': alert.instrument.source,
    'symbol': alert.instrument.symbol,
    'scale': alert.priceScale,
    'level': alert.level,
  });

  /// `null` for a payload this app did not write.
  static AlertTap? decodePayload(String? payload) {
    if (payload == null) return null;
    try {
      final map = jsonDecode(payload) as Map<String, dynamic>;
      return AlertTap(
        instrument: InstrumentId(
          source: map['source'] as String,
          symbol: map['symbol'] as String,
        ),
        priceScale: map['scale'] as int,
        level: map['level'] as int?,
      );
    } on Object {
      return null;
    }
  }

  static Future<Either<Failure, T>> _guard<T>(Future<T> Function() f) async {
    try {
      return Right(await f());
    } on Object catch (e) {
      return Left(UnexpectedFailure('notification: $e'));
    }
  }
}
