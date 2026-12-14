import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import 'package:sandchart_mobile/core/error/failures.dart';
import 'package:sandchart_mobile/core/usecase/usecase.dart';
import 'package:sandchart_mobile/features/settings/domain/entities/app_info.dart';
import 'package:sandchart_mobile/features/settings/domain/repositories/app_info_repository.dart';
import 'package:sandchart_mobile/features/settings/domain/usecases/get_app_info.dart';

class _MockRepo extends Mock implements AppInfoRepository;

void main() {
  late _MockRepo repo;
  late GetAppInfo useCase;

  setUp(() {
    repo = _MockRepo();
    useCase = GetAppInfo(repo);
  });

  test('returns the repository result', () async {
    const info = AppInfo(bridgeVersion: '0.1.0', coreRevision: 'abc');
    when(() => repo.getAppInfo()).thenAnswer((_) async => const Right(info));
    expect(
      await useCase(const NoParams()),
      const Right<Failure, AppInfo>(info),
    );
  });

  test('short revision is the first 7 characters', () {
    const info = AppInfo(
      bridgeVersion: '0.1.0',
      coreRevision: '8ca6aa51a7bc17ad310d71c92dbdc478b1860117',
    );
    expect(info.shortCoreRevision, '8ca6aa5');
  });
}
