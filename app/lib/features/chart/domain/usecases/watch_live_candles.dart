import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import 'package:sandchart_mobile/core/error/failures.dart';
import 'package:sandchart_mobile/core/usecase/usecase.dart';
import 'package:sandchart_mobile/features/chart/domain/entities/live_update.dart';
import 'package:sandchart_mobile/features/chart/domain/repositories/chart_repository.dart';
import 'package:sandchart_mobile/features/chart/domain/usecases/chart_params.dart';

@injectable
class WatchLiveCandles implements StreamUseCase<LiveUpdate, ChartParams> {
  const WatchLiveCandles(this._repository);

  final ChartRepository _repository;

  @override
  Stream<Either<Failure, LiveUpdate>> call(ChartParams params) =>
      _repository.watchLive(params.id, params.timeframe);
}
