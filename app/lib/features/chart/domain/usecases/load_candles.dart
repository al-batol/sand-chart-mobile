import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import 'package:sandchart_mobile/core/error/failures.dart';
import 'package:sandchart_mobile/core/usecase/usecase.dart';
import 'package:sandchart_mobile/features/chart/domain/entities/candle_page.dart';
import 'package:sandchart_mobile/features/chart/domain/repositories/chart_repository.dart';
import 'package:sandchart_mobile/features/chart/domain/usecases/chart_params.dart';

/// The newest candles of a chart; also the backfill after the app resumes.
@injectable
class LoadCandles implements UseCase<CandlePage, ChartParams> {
  const LoadCandles(this._repository);

  final ChartRepository _repository;

  @override
  Future<Either<Failure, CandlePage>> call(ChartParams params) =>
      _repository.loadCandles(params.id, params.timeframe);
}
