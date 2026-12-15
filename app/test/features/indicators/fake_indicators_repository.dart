import 'dart:typed_data';

import 'package:fpdart/fpdart.dart';

import 'package:sandchart_mobile/core/di/injection.dart';
import 'package:sandchart_mobile/core/error/failures.dart';
import 'package:sandchart_mobile/features/chart/domain/entities/instrument.dart';
import 'package:sandchart_mobile/features/chart/domain/entities/timeframe.dart';
import 'package:sandchart_mobile/features/indicators/domain/entities/chart_indicator.dart';
import 'package:sandchart_mobile/features/indicators/domain/entities/indicator.dart';
import 'package:sandchart_mobile/features/indicators/domain/repositories/indicators_repository.dart';
import 'package:sandchart_mobile/features/indicators/domain/usecases/catalog_usecases.dart';
import 'package:sandchart_mobile/features/indicators/domain/usecases/chart_indicator_usecases.dart';
import 'package:sandchart_mobile/features/indicators/presentation/cubit/indicators_cubit.dart';

/// An in-memory indicators repository: a fixed catalog, a list kept in
/// memory and no results, for page and router tests.
class FakeIndicatorsRepository implements IndicatorsRepository {
  FakeIndicatorsRepository({
    this.catalogValue = const IndicatorCatalog(indicators: []),
  });

  final IndicatorCatalog catalogValue;
  List<ChartIndicator> items = [];
  List<IndicatorResult> results = [];
  int _ids = 0;

  @override
  Future<Either<Failure, IndicatorCatalog>> catalog() async =>
      Right(catalogValue);

  @override
  Future<Either<Failure, List<ChartIndicator>>> chartIndicators() async =>
      Right(items);

  @override
  Future<Either<Failure, Unit>> saveChartIndicators(
    List<ChartIndicator> items,
  ) async {
    this.items = items;
    return const Right(unit);
  }

  @override
  Future<Either<Failure, List<IndicatorResult>>> compute(
    InstrumentId id,
    Timeframe timeframe,
    int fromTime,
  ) async => Right(results);

  @override
  Future<Either<Failure, IndicatorInspection>> inspect(Uint8List bytes) async =>
      const Left(InvalidInputFailure('fake'));

  @override
  Future<Either<Failure, IndicatorDefinition>> install(Uint8List bytes) async =>
      const Left(InvalidInputFailure('fake'));

  @override
  Future<Either<Failure, Unit>> uninstall(String id) async => const Right(unit);

  @override
  String newInstanceId() => 'i${++_ids}';
}

class _NoPicker implements IndicatorFilePicker {
  @override
  Future<Either<Failure, PickedFile?>> pickWasm() async => const Right(null);
}

/// Registers an [IndicatorsCubit] over [repo] (a fresh fake by default).
void registerFakeIndicatorsCubit([IndicatorsRepository? repo]) {
  final r = repo ?? FakeIndicatorsRepository();
  if (getIt.isRegistered<IndicatorsCubit>()) {
    // A factory unregisters synchronously; nothing to await.
    // ignore: discarded_futures
    getIt.unregister<IndicatorsCubit>();
  }
  getIt.registerFactory<IndicatorsCubit>(
    () => IndicatorsCubit(
      LoadIndicatorCatalog(r),
      LoadChartIndicators(r),
      SaveChartIndicators(r),
      NewChartIndicator(r),
      ComputeIndicators(r),
      PickIndicatorFile(_NoPicker(), r),
      InstallIndicator(r),
      UninstallIndicator(r),
    ),
  );
}
