import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';

import 'package:sandchart_mobile/core/di/injection.config.dart';
import 'package:sandchart_mobile/core/engine/engine_handle.dart';
import 'package:sandchart_mobile/core/engine/engine_host_policy.dart';
import 'package:sandchart_mobile/core/network/dio_client.dart';
import 'package:sandchart_mobile/core/network/host_policy.dart';

final GetIt getIt = GetIt.instance;

/// Registers everything annotated with `@injectable`, `@lazySingleton` and
/// friends, plus the [CoreModule] below. Run `dart run build_runner build`
/// after adding or changing an annotated class.
@InjectableInit()
Future<void> configureDependencies({String? environment}) =>
    getIt.init(environment: environment);

/// Third-party and async objects that cannot carry annotations themselves.
@module
abstract class CoreModule {
  @preResolve
  @singleton
  Future<EngineHandle> engine() => EngineHandle.open();

  @lazySingleton
  HostPolicy hostPolicy(EngineHandle engine) => EngineHostPolicy(engine);

  @lazySingleton
  Dio dio(HostPolicy hostPolicy) => createDio(hostPolicy: hostPolicy);
}
