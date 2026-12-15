import 'package:flutter_test/flutter_test.dart';
import 'package:sandchart_bridge/sandchart_bridge.dart';

import 'package:sandchart_mobile/core/engine/bridge_failure.dart';
import 'package:sandchart_mobile/core/error/failures.dart';

void main() {
  BridgeError err(BridgeErrorKind kind) =>
      BridgeError(kind: kind, message: 'm');

  test('each bridge error kind maps to its Failure', () {
    expect(
      failureFromError(err(BridgeErrorKind.provider)),
      const ProviderFailure('m'),
    );
    expect(
      failureFromError(err(BridgeErrorKind.storage)),
      const StorageFailure('m'),
    );
    expect(
      failureFromError(err(BridgeErrorKind.invalidInput)),
      const InvalidInputFailure('m'),
    );
    expect(
      failureFromError(err(BridgeErrorKind.moduleOff)),
      const ModuleOffFailure('m'),
    );
    expect(
      failureFromError(err(BridgeErrorKind.other)),
      const UnexpectedFailure('m'),
    );
  });

  test('anything else is unexpected', () {
    expect(failureFromError(StateError('x')), isA<UnexpectedFailure>());
  });
}
