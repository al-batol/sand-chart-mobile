import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

import 'package:sandchart_mobile/core/error/failures.dart';
import 'package:sandchart_mobile/core/usecase/usecase.dart';
import 'package:sandchart_mobile/features/chart/domain/entities/instrument.dart';
import 'package:sandchart_mobile/features/chart/domain/entities/timeframe.dart';
import 'package:sandchart_mobile/features/indicators/domain/entities/chart_indicator.dart';
import 'package:sandchart_mobile/features/indicators/domain/entities/indicator.dart';
import 'package:sandchart_mobile/features/indicators/domain/repositories/indicators_repository.dart';
import 'package:sandchart_mobile/features/indicators/domain/usecases/catalog_usecases.dart';
import 'package:sandchart_mobile/features/indicators/domain/usecases/chart_indicator_usecases.dart';

part 'indicators_cubit.freezed.dart';

enum IndicatorsStatus { initial, loading, ready, failure }

@freezed
abstract class IndicatorsState with _$IndicatorsState {
  const factory IndicatorsState({
    @Default(IndicatorsStatus.initial) IndicatorsStatus status,
    @Default(IndicatorCatalog(indicators: [])) IndicatorCatalog catalog,

    /// The chart's indicators, in order.
    @Default(<ChartIndicator>[]) List<ChartIndicator> items,

    /// The last computed result per instance id.
    @Default(<String, IndicatorResult>{}) Map<String, IndicatorResult> results,

    /// Bumped whenever the indicators change, so the chart computes again.
    @Default(0) int revision,

    /// Why loading or computing failed.
    Failure? failure,
  }) = _IndicatorsState;

  const IndicatorsState._();

  IndicatorMeta? metaOf(ChartIndicator item) =>
      catalog.byId(item.moduleId)?.meta;
}

/// The indicators of one chart: the catalog, the chart's list and its
/// computed results. Created per chart surface.
@injectable
class IndicatorsCubit extends Cubit<IndicatorsState> {
  IndicatorsCubit(
    this._loadCatalog,
    this._loadItems,
    this._save,
    this._newItem,
    this._compute,
    this._pick,
    this._install,
    this._uninstall,
  ) : super(const IndicatorsState());

  final LoadIndicatorCatalog _loadCatalog;
  final LoadChartIndicators _loadItems;
  final SaveChartIndicators _save;
  final NewChartIndicator _newItem;
  final ComputeIndicators _compute;
  final PickIndicatorFile _pick;
  final InstallIndicator _install;
  final UninstallIndicator _uninstall;

  /// Increases with every compute request; an older answer is dropped.
  int _computeSeq = 0;

  Future<void> load() async {
    emit(state.copyWith(status: IndicatorsStatus.loading));
    final catalog = await _loadCatalog(const NoParams());
    final items = await _loadItems(const NoParams());
    if (isClosed) return;
    switch ((catalog.getRight().toNullable(), items.getRight().toNullable())) {
      case (final c?, final i?):
        emit(
          state.copyWith(
            status: IndicatorsStatus.ready,
            catalog: c,
            items: i,
            failure: null,
            revision: state.revision + 1,
          ),
        );
      default:
        emit(
          state.copyWith(
            status: IndicatorsStatus.failure,
            failure:
                catalog.getLeft().toNullable() ?? items.getLeft().toNullable(),
          ),
        );
    }
  }

  /// Computes the visible indicators for the open chart; [fromTime] is the
  /// open time of its first loaded bar. Nothing to compute keeps no results.
  Future<void> compute(
    InstrumentId id,
    Timeframe timeframe,
    int fromTime,
  ) async {
    final seq = ++_computeSeq;
    if (!state.items.any((i) => !i.hidden)) {
      if (state.results.isNotEmpty) emit(state.copyWith(results: const {}));
      return;
    }
    final r = await _compute(
      ComputeIndicatorsParams(id: id, timeframe: timeframe, fromTime: fromTime),
    );
    if (isClosed || seq != _computeSeq) return;
    r.match(
      (f) => emit(state.copyWith(failure: f)),
      (results) => emit(
        state.copyWith(
          results: {for (final res in results) res.instance: res},
          failure: null,
        ),
      ),
    );
  }

  /// Adds [definition] with default parameters at the end of the list.
  Future<Failure?> add(IndicatorDefinition definition) =>
      _store([...state.items, _newItem(definition)]);

  /// Replaces the indicator with the same instance id (new params, colours).
  Future<Failure?> update(ChartIndicator item) => _store(
    state.items.map((i) => i.instance == item.instance ? item : i).toList(),
  );

  Future<Failure?> toggleHidden(String instance) => _store(
    state.items
        .map((i) => i.instance == instance ? i.copyWith(hidden: !i.hidden) : i)
        .toList(),
  );

  Future<Failure?> remove(String instance) =>
      _store([...state.items.where((i) => i.instance != instance)]);

  /// Lets the user pick a `.wasm` file and checks it. Right(null) when the
  /// user cancelled.
  Future<Either<Failure, (PickedFile, IndicatorInspection)?>> pickFile() =>
      _pick(const NoParams());

  /// Installs a checked file and reloads the catalog.
  Future<Either<Failure, IndicatorDefinition>> install(PickedFile file) async {
    final r = await _install(file);
    if (r.isRight()) await load();
    return r;
  }

  /// Uninstalls a module; its chart indicators go with it.
  Future<Failure?> uninstall(String moduleId) async {
    final r = await _uninstall(moduleId);
    if (r.isRight()) await load();
    return r.getLeft().toNullable();
  }

  Future<Failure?> _store(List<ChartIndicator> items) async {
    final saved = await _save((items, state.catalog));
    if (isClosed) return null;
    if (saved case Left(:final value)) return value;
    // Results of removed indicators go too; changed ones are replaced on the
    // next compute, which the new revision asks for.
    final keep = {for (final i in items) i.instance};
    emit(
      state.copyWith(
        items: items,
        results: {
          for (final e in state.results.entries)
            if (keep.contains(e.key)) e.key: e.value,
        },
        revision: state.revision + 1,
      ),
    );
    return null;
  }
}
