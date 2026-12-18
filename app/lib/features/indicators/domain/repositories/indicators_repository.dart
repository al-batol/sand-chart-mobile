import 'dart:typed_data';

import 'package:fpdart/fpdart.dart';

import 'package:sandchart_mobile/core/error/failures.dart';
import 'package:sandchart_mobile/features/chart/domain/entities/instrument.dart';
import 'package:sandchart_mobile/features/chart/domain/entities/timeframe.dart';
import 'package:sandchart_mobile/features/indicators/domain/entities/chart_indicator.dart';
import 'package:sandchart_mobile/features/indicators/domain/entities/indicator.dart';

abstract interface class IndicatorsRepository {
  /// Built-ins first, then installed indicators by name, with load failures.
  Future<Either<Failure, IndicatorCatalog>> catalog();

  /// Checks a `.wasm` file without installing it. A file that is not a valid
  /// indicator is an [InvalidInputFailure] with the engine's reason.
  Future<Either<Failure, IndicatorInspection>> inspect(Uint8List bytes);

  /// Installs a `.wasm` file, replacing an installed one with the same id.
  Future<Either<Failure, IndicatorDefinition>> install(Uint8List bytes);

  /// Uninstalls an installed indicator; its chart indicators go with it.
  Future<Either<Failure, Unit>> uninstall(String id);

  /// The chart's indicators, in order, parameters resolved by the engine.
  Future<Either<Failure, List<ChartIndicator>>> chartIndicators();

  /// Replaces the chart's indicators, keeping their order.
  Future<Either<Failure, Unit>> saveChartIndicators(List<ChartIndicator> items);

  /// Computes every visible chart indicator for a pair and timeframe and
  /// keeps the bars with an open time at or after [fromTime].
  Future<Either<Failure, List<IndicatorResult>>> compute(
    InstrumentId id,
    Timeframe timeframe,
    int fromTime,
  );

  /// A new unique instance id.
  String newInstanceId();
}

/// A file the user picked: its name and bytes.
final class PickedFile {
  const PickedFile({required this.name, required this.bytes});

  final String name;
  final Uint8List bytes;
}

/// Lets the user pick a `.wasm` file from the device.
abstract interface class IndicatorFilePicker {
  /// The picked file, or null when the user cancelled.
  Future<Either<Failure, PickedFile?>> pickWasm();
}
