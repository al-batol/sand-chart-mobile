import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http_mock_adapter/http_mock_adapter.dart';

import 'package:sandchart_mobile/core/error/failures.dart';
import 'package:sandchart_mobile/core/network/dio_client.dart';
import 'package:sandchart_mobile/core/network/dio_error_mapper.dart';
import 'package:sandchart_mobile/core/network/host_policy.dart';
import 'package:sandchart_mobile/core/network/interceptors/retry_interceptor.dart';

void main() {
  late Dio dio;
  late DioAdapter adapter;

  setUp(() {
    dio = createDio(
      hostPolicy: const StaticHostPolicy({
        'api.github.com',
        '*.binance.vision',
      }),
    );
    adapter = DioAdapter(dio: dio);
    dio.httpClientAdapter = adapter;
  });

  test('an allowed host is fetched', () async {
    adapter.onGet(
      'https://api.github.com/repos',
      (s) => s.reply(200, {'ok': true}),
    );
    final r = await dio.get<Map<String, dynamic>>(
      'https://api.github.com/repos',
    );
    expect(r.data, {'ok': true});
  });

  test('a wildcard host matches subdomains only', () {
    const p = StaticHostPolicy({'*.binance.vision'});
    expect(
      StaticHostPolicy.matches(p.hosts, 'data-api.binance.vision'),
      isTrue,
    );
    expect(
      StaticHostPolicy.matches(p.hosts, 'binance.vision.evil.com'),
      isFalse,
    );
  });

  test('an undeclared host is refused before sending', () async {
    adapter.onGet('https://evil.example.com/x', (s) => s.reply(200, 'leak'));
    try {
      await dio.get<String>('https://evil.example.com/x');
      fail('should have thrown');
    } on DioException catch (e) {
      expect(
        mapDioException(e),
        const HostNotAllowedFailure('evil.example.com'),
      );
    }
  });

  test('a 404 maps to NetworkFailure with its status', () async {
    adapter.onGet('https://api.github.com/missing', (s) => s.reply(404, null));
    try {
      await dio.get<void>('https://api.github.com/missing');
      fail('should have thrown');
    } on DioException catch (e) {
      final f = mapDioException(e);
      expect(f, isA<NetworkFailure>());
      expect((f as NetworkFailure).statusCode, 404);
    }
  });

  test('retry backoff doubles and is capped at 30 s', () {
    final r = RetryInterceptor(Dio());
    expect(r.delayFor(0, null), const Duration(seconds: 1));
    expect(r.delayFor(1, null), const Duration(seconds: 2));
    expect(r.delayFor(2, null), const Duration(seconds: 4));
    expect(r.delayFor(10, null), const Duration(seconds: 30));
  });
}
