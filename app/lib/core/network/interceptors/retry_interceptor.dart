import 'dart:async';

import 'package:dio/dio.dart';

/// Retries idempotent requests (GET, HEAD) on connection errors, timeouts,
/// 429 and 5xx, with exponential backoff (1 s, 2 s, 4 s ... capped at 30 s,
/// as the core does). Honours `Retry-After` in seconds.
class RetryInterceptor extends Interceptor {
  RetryInterceptor(
    this._dio, {
    this.maxRetries = 3,
    this.baseDelay = const Duration(seconds: 1),
    this.maxDelay = const Duration(seconds: 30),
  });

  final Dio _dio;
  final int maxRetries;
  final Duration baseDelay;
  final Duration maxDelay;

  static const _attemptKey = 'retry_attempt';

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final options = err.requestOptions;
    final attempt = (options.extra[_attemptKey] as int?) ?? 0;
    if (attempt >= maxRetries || !_shouldRetry(err)) {
      return handler.next(err);
    }
    await Future<void>.delayed(delayFor(attempt, err.response));
    options.extra[_attemptKey] = attempt + 1;
    try {
      handler.resolve(await _dio.fetch<dynamic>(options));
    } on DioException catch (e) {
      handler.next(e);
    }
  }

  Duration delayFor(int attempt, Response<dynamic>? response) {
    final retryAfter = int.tryParse(
      response?.headers.value('retry-after') ?? '',
    );
    if (retryAfter != null) {
      final d = Duration(seconds: retryAfter);
      return d > maxDelay ? maxDelay : d;
    }
    final d = baseDelay * (1 << attempt);
    return d > maxDelay ? maxDelay : d;
  }

  bool _shouldRetry(DioException e) {
    final method = e.requestOptions.method.toUpperCase();
    if (method != 'GET' && method != 'HEAD') return false;
    switch (e.type) {
      case DioExceptionType.connectionError:
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.transformTimeout:
        return true;
      case DioExceptionType.badResponse:
        final code = e.response?.statusCode ?? 0;
        return code == 429 || code >= 500;
      case DioExceptionType.cancel:
      case DioExceptionType.badCertificate:
      case DioExceptionType.unknown:
        return false;
    }
  }
}
