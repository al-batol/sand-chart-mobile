import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import 'package:sandchart_mobile/core/error/failures.dart';
import 'package:sandchart_mobile/core/usecase/usecase.dart';
import 'package:sandchart_mobile/features/chart/domain/entities/instrument.dart';
import 'package:sandchart_mobile/features/chart/domain/entities/timeframe.dart';
import 'package:sandchart_mobile/features/indicators/domain/entities/chart_indicator.dart';
import 'package:sandchart_mobile/features/indicators/domain/entities/indicator.dart';
import 'package:sandchart_mobile/features/indicators/domain/entities/indicator_param.dart';
import 'package:sandchart_mobile/features/indicators/domain/repositories/indicators_repository.dart';

/// The chart's indicators, in order.
@injectable
class LoadChartIndicators implements UseCase<List<ChartIndicator>, NoParams> {
  const LoadChartIndicators(this._repository);

  final IndicatorsRepository _repository;

  @override
  Future<Either<Failure, List<ChartIndicator>>> call(NoParams params) =>
      _repository.chartIndicators();
}

/// Stores the chart's indicators. Parameters a module does not accept are
/// refused here, before the engine would silently reset them to defaults.
@injectable
class SaveChartIndicators
    implements UseCase<Unit, (List<ChartIndicator>, IndicatorCatalog)> {
  const SaveChartIndicators(this._repository);

  final IndicatorsRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(
    (List<ChartIndicator>, IndicatorCatalog) params,
  ) async {
    final (items, catalog) = params;
    for (final item in items) {
      final meta = catalog.byId(item.moduleId)?.meta;
      if (meta == null) continue; // a module that failed to load: keep as is
      for (final MapEntry(key: id, :value) in item.params.entries) {
        final spec = meta.param(id);
        if (spec == null || !spec.accepts(value)) {
          return Left(
            InvalidInputFailure('${meta.id}: bad value $value for $id'),
          );
        }
      }
    }
    return await _repository.saveChartIndicators(items);
  }
}

/// A new chart indicator for [IndicatorDefinition] with default parameters.
@injectable
class NewChartIndicator {
  const NewChartIndicator(this._repository);

  final IndicatorsRepository _repository;

  ChartIndicator call(IndicatorDefinition definition) => ChartIndicator(
    instance: _repository.newInstanceId(),
    moduleId: definition.id,
    params: {for (final p in definition.meta.params) p.id: p.defaultValue},
  );
}

final class ComputeIndicatorsParams extends Equatable {
  const ComputeIndicatorsParams({
    required this.id,
    required this.timeframe,
    required this.fromTime,
  });

  final InstrumentId id;
  final Timeframe timeframe;

  /// Open time (ms) of the chart's first loaded bar.
  final int fromTime;

  @override
  List<Object?> get props => [id, timeframe, fromTime];
}

/// Computes the visible chart indicators for the open chart.
@injectable
class ComputeIndicators
    implements UseCase<List<IndicatorResult>, ComputeIndicatorsParams> {
  const ComputeIndicators(this._repository);

  final IndicatorsRepository _repository;

  @override
  Future<Either<Failure, List<IndicatorResult>>> call(
    ComputeIndicatorsParams params,
  ) => _repository.compute(params.id, params.timeframe, params.fromTime);
}

/// The legend label of a chart indicator: its name and the parameters that
/// differ from nothing, e.g. `RSI 14` or `Bollinger 20 2.0`.
String indicatorLabel(ChartIndicator item, IndicatorMeta? meta) {
  if (meta == null) return item.moduleId;
  final values = [
    for (final p in meta.params)
      if (item.params[p.id] case final v? when v is! ToggleParam) paramText(v),
  ];
  return [meta.name, ...values].join(' ');
}
