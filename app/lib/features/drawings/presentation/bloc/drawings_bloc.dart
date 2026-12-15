import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

import 'package:sandchart_mobile/core/error/failures.dart';
import 'package:sandchart_mobile/features/chart/domain/entities/instrument.dart';
import 'package:sandchart_mobile/features/chart/domain/entities/timeframe.dart';
import 'package:sandchart_mobile/features/drawings/domain/entities/drawing.dart';
import 'package:sandchart_mobile/features/drawings/domain/entities/position_result.dart';
import 'package:sandchart_mobile/features/drawings/domain/usecases/drawing_usecases.dart';
import 'package:sandchart_mobile/features/drawings/presentation/mappers/drawing_view_mapper.dart';

part 'drawings_bloc.freezed.dart';
part 'drawings_event.dart';
part 'drawings_state.dart';

/// The drawings of the pair on the chart: a view of what the engine stores,
/// the session's undo history (up to [historyLimit] steps, reset when another
/// pair opens) and the outcomes of position drawings on the timeframe shown.
///
/// Edits apply at once and are saved in the order they were made; a failed
/// save reloads what the engine has, so the chart never shows a drawing that
/// is not stored.
@injectable
class DrawingsBloc extends Bloc<DrawingsEvent, DrawingsState> {
  DrawingsBloc(this._load, this._apply, this._outcomes)
    : super(const DrawingsState()) {
    on<DrawingsOpened>(_onOpened, transformer: restartable());
    on<DrawingsEditEvent>(_onEdit, transformer: sequential());
    on<DrawingsOutcomesRequested>(_onOutcomes, transformer: restartable());
  }

  static const int historyLimit = 200;

  final LoadDrawings _load;
  final ApplyDrawingStep _apply;
  final LoadPositionOutcomes _outcomes;

  Future<void> _onOpened(DrawingsOpened e, Emitter<DrawingsState> emit) async {
    final same = state.id == e.id;
    emit(
      DrawingsState(
        status: DrawingsStatus.loading,
        id: e.id,
        timeframe: e.timeframe,
        priceScale: e.priceScale,
        // The same pair on another timeframe keeps its drawings and history.
        drawings: same ? state.drawings : const [],
        undo: same ? state.undo : const [],
        redo: same ? state.redo : const [],
      ),
    );
    final result = await _load(e.id);
    result.match(
      (f) => emit(state.copyWith(status: DrawingsStatus.failure, failure: f)),
      (list) => emit(
        state.copyWith(
          status: DrawingsStatus.ready,
          drawings: list,
          failure: null,
        ),
      ),
    );
    add(const DrawingsOutcomesRequested());
  }

  Future<void> _onEdit(DrawingsEditEvent e, Emitter<DrawingsState> emit) async {
    final id = state.id;
    if (id == null) return;
    final DrawingStep step;
    var undo = state.undo;
    var redo = state.redo;
    switch (e) {
      case DrawingsStepCommitted(:final step):
        if (step.isEmpty) return;
        undo = [...undo, step];
        if (undo.length > historyLimit) undo = undo.sublist(1);
        redo = const [];
      case DrawingsUndone():
        if (undo.isEmpty) return;
        redo = [...redo, undo.last];
        undo = undo.sublist(0, undo.length - 1);
      case DrawingsRedone():
        if (redo.isEmpty) return;
        undo = [...undo, redo.last];
        redo = redo.sublist(0, redo.length - 1);
    }
    step = switch (e) {
      DrawingsStepCommitted(:final step) => step,
      DrawingsUndone() => inverseOf(redo.last),
      DrawingsRedone() => undo.last,
    };
    final replay = e is! DrawingsStepCommitted;
    emit(
      state.copyWith(
        drawings: _applied(state.drawings, step),
        undo: undo,
        redo: redo,
        failure: null,
        // Undo and redo change the list from here: the chart must apply it.
        revision: replay ? state.revision + 1 : state.revision,
      ),
    );
    final saved = await _apply(step);
    switch (saved) {
      case Right(:final value):
        final byId = {for (final d in value) d.id: d};
        emit(
          state.copyWith(
            drawings: [for (final d in state.drawings) byId[d.id] ?? d],
          ),
        );
        if (step.any(
          (s) => DrawingViewMapper.positionQuery(s.after ?? s.before!) != null,
        )) {
          add(const DrawingsOutcomesRequested());
        }
      case Left(:final value):
        // Show what is stored; the failed step leaves the history.
        final reloaded = await _load(id);
        emit(
          state.copyWith(
            drawings: reloaded.getOrElse((_) => state.drawings),
            undo: replay ? state.undo : _without(state.undo, step),
            failure: value,
            revision: state.revision + 1,
          ),
        );
    }
  }

  Future<void> _onOutcomes(
    DrawingsOutcomesRequested e,
    Emitter<DrawingsState> emit,
  ) async {
    final id = state.id;
    if (id == null) return;
    final queries = [
      for (final d in state.drawings) ?DrawingViewMapper.positionQuery(d),
    ];
    if (queries.isEmpty) {
      if (state.outcomes.isNotEmpty) emit(state.copyWith(outcomes: const {}));
      return;
    }
    final result = await _outcomes(
      PositionOutcomesParams(id, state.timeframe, queries),
    );
    // An outcome is a hint: a failure keeps the last ones.
    result.match((_) {}, (list) {
      emit(state.copyWith(outcomes: {for (final r in list) r.drawingId: r}));
    });
  }

  static List<Drawing> _applied(List<Drawing> list, DrawingStep step) {
    final byId = {for (final d in list) d.id: d};
    for (final e in step) {
      final after = e.after;
      if (after == null) {
        byId.remove(e.id);
      } else {
        byId[after.id] = after;
      }
    }
    return byId.values.toList()..sort((a, b) {
      final z = a.z.compareTo(b.z);
      return z != 0 ? z : a.id.compareTo(b.id);
    });
  }

  static List<DrawingStep> _without(List<DrawingStep> undo, DrawingStep step) =>
      undo.isNotEmpty && identical(undo.last, step)
      ? undo.sublist(0, undo.length - 1)
      : undo;
}
