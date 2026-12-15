import 'package:sandchart_bridge/sandchart_bridge.dart';

import 'package:sandchart_mobile/core/error/failures.dart';

/// Maps whatever a bridge call threw to a [Failure]. Repositories call this in
/// their `catch` so no exception crosses the repository boundary.
Failure failureFromError(Object error) => switch (error) {
  BridgeError(:final kind, :final message) => switch (kind) {
    BridgeErrorKind.provider => ProviderFailure(message),
    BridgeErrorKind.storage => StorageFailure(message),
    BridgeErrorKind.invalidInput => InvalidInputFailure(message),
    BridgeErrorKind.moduleOff => ModuleOffFailure(message),
    BridgeErrorKind.other => UnexpectedFailure(message),
  },
  _ => UnexpectedFailure('$error'),
};
