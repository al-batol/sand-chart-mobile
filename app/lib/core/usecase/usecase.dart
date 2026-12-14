import 'package:fpdart/fpdart.dart';

import 'package:sandchart_mobile/core/error/failures.dart';

/// A use case: one business action, called by BLoCs and Cubits.
///
/// ```dart
/// final result = await loadCandles(LoadCandlesParams(...));
/// result.match((failure) => ..., (candles) => ...);
/// ```
abstract interface class UseCase<T, P> {
  Future<Either<Failure, T>> call(P params);
}

/// A use case that yields values over time (live candles, connection state).
/// Errors arrive as `Left` values in the stream, never as stream errors.
abstract interface class StreamUseCase<T, P> {
  Stream<Either<Failure, T>> call(P params);
}

/// For use cases that take no input.
final class NoParams {
  const NoParams();
}
