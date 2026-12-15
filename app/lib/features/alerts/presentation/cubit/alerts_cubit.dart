import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

import 'package:sandchart_mobile/core/error/failures.dart';
import 'package:sandchart_mobile/core/usecase/usecase.dart';
import 'package:sandchart_mobile/features/alerts/domain/entities/alert_tap.dart';
import 'package:sandchart_mobile/features/alerts/domain/entities/price_alert.dart';
import 'package:sandchart_mobile/features/alerts/domain/usecases/create_alert.dart';
import 'package:sandchart_mobile/features/alerts/domain/usecases/delete_alert.dart';
import 'package:sandchart_mobile/features/alerts/domain/usecases/notify_fired_alert.dart';
import 'package:sandchart_mobile/features/alerts/domain/usecases/rearm_alert.dart';
import 'package:sandchart_mobile/features/alerts/domain/usecases/watch_alert_taps.dart';
import 'package:sandchart_mobile/features/alerts/domain/usecases/watch_alerts.dart';
import 'package:sandchart_mobile/features/alerts/domain/usecases/watch_fired_alerts.dart';

part 'alerts_cubit.freezed.dart';

enum AlertsStatus { initial, loading, ready, failure }

@freezed
abstract class AlertsState with _$AlertsState {
  const factory AlertsState({
    @Default(AlertsStatus.initial) AlertsStatus status,
    @Default(<PriceAlert>[]) List<PriceAlert> alerts,

    /// The engine's message when [status] is failure.
    String? error,

    /// The last alert that fired, until [AlertsCubit.firedHandled].
    PriceAlert? fired,

    /// A tapped notification, until [AlertsCubit.tapHandled].
    AlertTap? tap,
  }) = _AlertsState;

  const AlertsState._();

  List<PriceAlert> get active => alerts.where((a) => a.active).toList();

  /// Fired alerts, the latest first.
  List<PriceAlert> get triggered => alerts.where((a) => !a.active).toList()
    ..sort(
      (a, b) => (b.triggeredAt ?? b.createdAt).compareTo(
        a.triggeredAt ?? a.createdAt,
      ),
    );
}

/// App-wide (provided above the router): keeps the alert list, and reports
/// firings and notification taps to `AlertsListener`, which has the
/// localised text and the router.
@injectable
class AlertsCubit extends Cubit<AlertsState> {
  AlertsCubit(
    this._watchAlerts,
    this._watchFired,
    this._watchTaps,
    this._create,
    this._delete,
    this._rearm,
    this._notify,
  ) : super(const AlertsState());

  final WatchAlerts _watchAlerts;
  final WatchFiredAlerts _watchFired;
  final WatchAlertTaps _watchTaps;
  final CreateAlert _create;
  final DeleteAlert _delete;
  final RearmAlert _rearm;
  final NotifyFiredAlert _notify;
  final List<StreamSubscription<void>> _subs = [];

  void start() {
    if (_subs.isNotEmpty) return;
    emit(state.copyWith(status: AlertsStatus.loading));
    _subs
      ..add(
        _watchAlerts(const NoParams()).listen(
          (result) => emit(
            result.match(
              (f) => state.copyWith(
                status: AlertsStatus.failure,
                error: f.message,
              ),
              (alerts) => state.copyWith(
                status: AlertsStatus.ready,
                alerts: alerts,
                error: null,
              ),
            ),
          ),
        ),
      )
      ..add(
        _watchFired(
          const NoParams(),
        ).listen((r) => r.match((_) {}, (a) => emit(state.copyWith(fired: a)))),
      )
      ..add(
        _watchTaps(
          const NoParams(),
        ).listen((r) => r.match((_) {}, (t) => emit(state.copyWith(tap: t)))),
      );
  }

  /// Returns the failure, or `null` when the alert was created.
  Future<Failure?> create(NewAlert alert) async =>
      (await _create(alert)).getLeft().toNullable();

  Future<Failure?> delete(String id) async =>
      (await _delete(id)).getLeft().toNullable();

  Future<Failure?> rearm(String id) async =>
      (await _rearm(id)).getLeft().toNullable();

  /// Shows the OS notification of [alert] with localised text.
  Future<void> notify(
    PriceAlert alert, {
    required String title,
    required String body,
  }) => _notify(NotifyFiredAlertParams(alert, title: title, body: body));

  void firedHandled() => emit(state.copyWith(fired: null));

  void tapHandled() => emit(state.copyWith(tap: null));

  @override
  Future<void> close() async {
    for (final s in _subs) {
      await s.cancel();
    }
    await super.close();
  }
}
