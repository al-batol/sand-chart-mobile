import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import 'package:sandchart_mobile/core/error/failures.dart';
import 'package:sandchart_mobile/core/usecase/usecase.dart';
import 'package:sandchart_mobile/features/chart/domain/entities/last_chart.dart';
import 'package:sandchart_mobile/features/chart/domain/repositories/chart_repository.dart';
import 'package:sandchart_mobile/features/chart/domain/usecases/chart_params.dart';

/// The chart to open at start-up.
@injectable
class GetLastChart implements UseCase<LastChart, NoParams> {
  const GetLastChart(this._repository);

  final ChartRepository _repository;

  @override
  Future<Either<Failure, LastChart>> call(NoParams params) =>
      _repository.lastChart();
}

/// Remembers the open chart for the next start.
@injectable
class SaveLastChart implements UseCase<Unit, ChartParams> {
  const SaveLastChart(this._repository);

  final ChartRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(ChartParams params) =>
      _repository.saveLastChart(params.id, params.timeframe);
}
