import 'package:equatable/equatable.dart';

/// What a use case returns on the left of `Either<Failure, T>`.
///
/// Pure Dart: domain code depends on this file. Data layers map bridge errors
/// and Dio errors to these types; presentation turns them into messages.
sealed class Failure extends Equatable {
  const Failure(this.message);

  /// English technical detail for logs. Not shown to users as is.
  final String message;

  @override
  List<Object?> get props => [runtimeType, message];
}

/// The exchange (data provider) failed, refused or rate limited us.
final class ProviderFailure extends Failure {
  const ProviderFailure(super.message);
}

/// The local database failed.
final class StorageFailure extends Failure {
  const StorageFailure(super.message);
}

/// The engine refused the input (unknown pair, bad timeframe, rule broken).
final class InvalidInputFailure extends Failure {
  const InvalidInputFailure(super.message);
}

/// The module that serves this data source is turned off in Settings.
final class ModuleOffFailure extends Failure {
  const ModuleOffFailure(super.message);
}

/// A Dart-side HTTP request (Dio) failed: no connection, timeout, bad status.
final class NetworkFailure extends Failure {
  const NetworkFailure(super.message, {this.statusCode});

  final int? statusCode;

  @override
  List<Object?> get props => [...super.props, statusCode];
}

/// A request to a host that no enabled module declares was blocked.
final class HostNotAllowedFailure extends Failure {
  const HostNotAllowedFailure(this.host) : super('host not allowed: $host');

  final String host;
}

/// Anything else. Should be rare; log it.
final class UnexpectedFailure extends Failure {
  const UnexpectedFailure(super.message);
}
