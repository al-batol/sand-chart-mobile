import 'package:fpdart/fpdart.dart';

import 'package:sandchart_mobile/core/error/failures.dart';
import 'package:sandchart_mobile/features/connection/domain/entities/connection_status.dart';

abstract interface class ConnectionRepository {
  /// The current status first, then every change.
  Stream<Either<Failure, ConnectionStatus>> watchStatus();
}
