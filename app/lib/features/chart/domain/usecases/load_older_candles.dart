import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import 'package:sandchart_mobile/core/error/failures.dart';
import 'package:sandchart_mobile/core/usecase/usecase.dart';
import 'package:sandchart_mobile/features/chart/domain/entities/candle_page.dart';
import 'package:sandchart_mobile/features/chart/domain/repositories/chart_repository.dart';
import 'package:sandchart_mobile/features/chart/domain/usecases/chart_params.dart';

/// The page before the oldest loaded candle, when the user scrolls back.
@injectable
class LoadOlderCandles implements UseCase<CandlePage, OlderCandlesParams> {
  const LoadOlderCandles(this._repository);

  final ChartRepository _repository;

  @override
  Future<Either<Failure, CandlePage>> call(OlderCandlesParams params) =>
      _repository.loadCandles(
        params.id,
        params.timeframe,
        before: params.before,
      );
}
