import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import 'package:sandchart_mobile/core/error/failures.dart';
import 'package:sandchart_mobile/core/usecase/usecase.dart';
import 'package:sandchart_mobile/features/settings/domain/entities/app_info.dart';
import 'package:sandchart_mobile/features/settings/domain/usecases/get_app_info.dart';
import 'package:sandchart_mobile/features/settings/presentation/cubit/about_cubit.dart';

class _MockGetAppInfo extends Mock implements GetAppInfo;

void main() {
  const info = AppInfo(bridgeVersion: '0.1.0', coreRevision: 'abc');
  late _MockGetAppInfo getAppInfo;

  setUpAll(() => registerFallbackValue(const NoParams()));
  setUp(() => getAppInfo = _MockGetAppInfo());

  blocTest<AboutCubit, AboutState>(
    'emits loading then ready',
    setUp: () =>
        when(() => getAppInfo(any()))
            .thenAnswer((_) async => const Right(info)),
    build: () => AboutCubit(getAppInfo),
    act: (cubit) => cubit.load(),
    expect: () => const [AboutState.loading(), AboutState.ready(info)],
  );

  blocTest<AboutCubit, AboutState>(
    'emits loading then failure',
    setUp: () =>
        when(() => getAppInfo(any()))
            .thenAnswer((_) async => const Left(UnexpectedFailure('boom'))),
    build: () => AboutCubit(getAppInfo),
    act: (cubit) => cubit.load(),
    expect: () => const [AboutState.loading(), AboutState.failure('boom')],
  );
}
