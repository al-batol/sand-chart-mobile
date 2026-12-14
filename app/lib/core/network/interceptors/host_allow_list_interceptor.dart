import 'package:dio/dio.dart';

import 'package:sandchart_mobile/core/network/host_policy.dart';

/// Refuses a request before it is sent when its host is not allowed.
/// The error carries [HostNotAllowedException]; `mapDioException` turns it
/// into a `HostNotAllowedFailure`.
class HostAllowListInterceptor extends Interceptor {
  HostAllowListInterceptor(this._policy);

  final HostPolicy _policy;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final host = options.uri.host;
    if (await _policy.allows(host)) {
      handler.next(options);
    } else {
      handler.reject(
        DioException(
          requestOptions: options,
          type: DioExceptionType.cancel,
          error: HostNotAllowedException(host),
          message: 'host not allowed: $host',
        ),
      );
    }
  }
}

class HostNotAllowedException implements Exception {
  const HostNotAllowedException(this.host);

  final String host;

  @override
  String toString() => 'HostNotAllowedException($host)';
}
