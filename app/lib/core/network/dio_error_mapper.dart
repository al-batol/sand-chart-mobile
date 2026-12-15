import 'package:dio/dio.dart';

import 'package:sandchart_mobile/core/error/failures.dart';
import 'package:sandchart_mobile/core/network/interceptors/host_allow_list_interceptor.dart';

/// Turns any error from a Dio call into a [Failure]. Data layers wrap Dio
/// calls with this and never let a `DioException` reach the domain.
Failure mapDioException(Object error) {
  if (error is! DioException) return UnexpectedFailure(error.toString());
  final inner = error.error;
  if (inner is HostNotAllowedException) {
    return HostNotAllowedFailure(inner.host);
  }
  return switch (error.type) {
    DioExceptionType.badResponse => NetworkFailure(
      'HTTP ${error.response?.statusCode} ${error.requestOptions.uri}',
      statusCode: error.response?.statusCode,
    ),
    DioExceptionType.connectionTimeout ||
    DioExceptionType.sendTimeout ||
    DioExceptionType.receiveTimeout ||
    DioExceptionType.transformTimeout => NetworkFailure(
      'timeout: ${error.requestOptions.uri}',
    ),
    DioExceptionType.connectionError => NetworkFailure(
      'no connection: ${error.message}',
    ),
    DioExceptionType.badCertificate => NetworkFailure(
      'bad certificate: ${error.requestOptions.uri}',
    ),
    DioExceptionType.cancel => NetworkFailure(
      'cancelled: ${error.requestOptions.uri}',
    ),
    DioExceptionType.unknown => UnexpectedFailure(
      error.message ?? error.toString(),
    ),
  };
}
