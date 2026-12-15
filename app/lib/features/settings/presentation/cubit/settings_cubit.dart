import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

import 'package:sandchart_mobile/core/error/failures.dart';
import 'package:sandchart_mobile/core/usecase/usecase.dart';
import 'package:sandchart_mobile/features/settings/domain/entities/app_settings.dart';
import 'package:sandchart_mobile/features/settings/domain/usecases/settings_usecases.dart';

part 'settings_cubit.freezed.dart';

enum SettingsStatus { initial, ready, failure }

/// The app's view of the engine's settings. `settings` always holds something
/// to draw with: the engine's defaults until it answers, and the last good
/// values after a failure.
@freezed
abstract class SettingsState with _$SettingsState {
  const factory SettingsState({
    @Default(SettingsStatus.initial) SettingsStatus status,
    @Default(AppSettings.defaults) AppSettings settings,
    Failure? failure,
  }) = _SettingsState;
}

/// App-wide: created in `main.dart`, provided above the router. Theme, candle
/// colours and language follow it live.
@lazySingleton
class SettingsCubit extends Cubit<SettingsState> {
  SettingsCubit(this._watch, this._update) : super(const SettingsState());

  final WatchSettings _watch;
  final UpdateSetting _update;
  StreamSubscription<Either<Failure, AppSettings>>? _sub;

  void start() {
    unawaited(_sub?.cancel());
    _sub = _watch(const NoParams()).listen(
      (result) => emit(
        result.match(
          (f) => state.copyWith(status: SettingsStatus.failure, failure: f),
          (s) => SettingsState(status: SettingsStatus.ready, settings: s),
        ),
      ),
    );
  }

  /// Stores a value; the engine's change event then updates the state. A
  /// refused value leaves the settings as they were and reports the failure.
  Future<void> set(SettingUpdate update) async {
    final result = await _update(update);
    result.match(
      (f) => emit(state.copyWith(status: SettingsStatus.failure, failure: f)),
      (_) {},
    );
  }

  @override
  Future<void> close() async {
    await _sub?.cancel();
    await super.close();
  }
}
