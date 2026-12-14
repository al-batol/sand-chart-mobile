import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:sandchart_mobile/core/error/failures.dart';
import 'package:sandchart_mobile/features/settings/data/datasources/app_info_engine_data_source.dart';
import 'package:sandchart_mobile/features/settings/data/repositories/app_info_repository_impl.dart';
import 'package:sandchart_mobile/features/settings/domain/entities/app_info.dart';

class _MockSource extends Mock implements AppInfoDataSource;

void main() {
  late _MockSource source;

  setUp(() => source = _MockSource());

  test('maps the data source values to AppInfo', () async {
    when(() => source.bridgeVersion()).thenReturn('0.1.0');
    when(() => source.coreRevision()).thenReturn('abc');
    final result = await AppInfoRepositoryImpl(source).getAppInfo();
    expect(
      result.getRight().toNullable(),
      const AppInfo(bridgeVersion: '0.1.0', coreRevision: 'abc'),
    );
  });

  test('a throwing bridge becomes a Failure, never an exception', () async {
    when(() => source.bridgeVersion()).thenThrow(StateError('not loaded'));
    final result = await AppInfoRepositoryImpl(source).getAppInfo();
    expect(result.getLeft().toNullable(), isA<UnexpectedFailure>());
  });
}
