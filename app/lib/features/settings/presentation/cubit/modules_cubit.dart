import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

import 'package:sandchart_mobile/core/error/failures.dart';
import 'package:sandchart_mobile/core/usecase/usecase.dart';
import 'package:sandchart_mobile/features/settings/domain/entities/engine_module.dart';
import 'package:sandchart_mobile/features/settings/domain/usecases/modules_usecases.dart';

part 'modules_cubit.freezed.dart';

enum ModulesStatus { initial, loading, ready, failure }

/// A one-off outcome the page shows in a snack bar.
sealed class ModulesNotice {
  const ModulesNotice();
}

final class DataCleared extends ModulesNotice {
  const DataCleared(this.candles);
  final int candles;
}

final class ActionFailed extends ModulesNotice {
  const ActionFailed(this.failure);
  final Failure failure;
}

@freezed
abstract class ModulesState with _$ModulesState {
  const factory ModulesState({
    @Default(ModulesStatus.initial) ModulesStatus status,
    @Default(<EngineModule>[]) List<EngineModule> modules,

    /// Id of the module being switched or cleared.
    String? busy,
    Failure? failure,
    ModulesNotice? notice,
  }) = _ModulesState;
}

@injectable
class ModulesCubit extends Cubit<ModulesState> {
  ModulesCubit(this._get, this._setEnabled, this._clear)
    : super(const ModulesState());

  final GetModules _get;
  final SetModuleEnabled _setEnabled;
  final ClearModuleData _clear;

  Future<void> load() async {
    if (state.modules.isEmpty) {
      emit(state.copyWith(status: ModulesStatus.loading));
    }
    final result = await _get(const NoParams());
    emit(
      result.match(
        (f) => state.copyWith(status: ModulesStatus.failure, failure: f),
        (m) => state.copyWith(
          status: ModulesStatus.ready,
          modules: m,
          failure: null,
        ),
      ),
    );
  }

  Future<void> setEnabled(String id, {required bool enabled}) async {
    emit(state.copyWith(busy: id, notice: null));
    final result = await _setEnabled(ModuleToggle(id, enabled: enabled));
    result.match(
      (f) => emit(state.copyWith(busy: null, notice: ActionFailed(f))),
      (_) => emit(state.copyWith(busy: null)),
    );
    await load(); // the engine is the truth: read the new state back
  }

  Future<void> clearData(String id) async {
    emit(state.copyWith(busy: id, notice: null));
    final result = await _clear(id);
    emit(
      state.copyWith(
        busy: null,
        notice: result.match(ActionFailed.new, DataCleared.new),
      ),
    );
    await load();
  }
}
