import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import 'package:sandchart_mobile/core/network/host_policy.dart';
import 'package:sandchart_mobile/core/network/interceptors/host_allow_list_interceptor.dart';
import 'package:sandchart_mobile/core/network/interceptors/retry_interceptor.dart';

/// Builds the one shared [Dio]. Market data does not go through Dio: it stays
/// in the Rust core. Dio is for indicator downloads, release notes and other
/// non-market HTTP (see docs/architecture.md).
Dio createDio({required HostPolicy hostPolicy, HttpClientAdapter? adapter}) {
  final dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 20),
      sendTimeout: const Duration(seconds: 20),
      headers: {'User-Agent': 'sandchart-mobile'},
    ),
  );
  if (adapter != null) dio.httpClientAdapter = adapter;
  dio.interceptors.addAll([
    HostAllowListInterceptor(hostPolicy),
    RetryInterceptor(dio),
    if (kDebugMode) LogInterceptor(requestHeader: false),
  ]);
  return dio;
}
