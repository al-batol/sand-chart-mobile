import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import 'package:sandchart_mobile/core/error/failures.dart';
import 'package:sandchart_mobile/core/usecase/usecase.dart';
import 'package:sandchart_mobile/features/chart/domain/entities/last_chart.dart';
import 'package:sandchart_mobile/features/chart/domain/entities/live_update.dart';
import 'package:sandchart_mobile/features/chart/domain/entities/timeframe.dart';
import 'package:sandchart_mobile/features/chart/domain/repositories/chart_repository.dart';
import 'package:sandchart_mobile/features/chart/domain/usecases/chart_params.dart';
import 'package:sandchart_mobile/features/chart/domain/usecases/last_chart_usecases.dart';
import 'package:sandchart_mobile/features/chart/domain/usecases/load_candles.dart';
import 'package:sandchart_mobile/features/chart/domain/usecases/load_older_candles.dart';
import 'package:sandchart_mobile/features/chart/domain/usecases/watch_live_candles.dart';

import '../helpers.dart';

class _MockRepository extends Mock implements ChartRepository;

void main() {
  late _MockRepository repository;

  setUp(() => repository = _MockRepository());

  test('LoadCandles asks for the newest page', () async {
    final page = pageOf([bar(0)]);
    when(() => repository.loadCandles(btc, Timeframe.h1))
        .thenAnswer((_) async => Right(page));
    final result = await LoadCandles(repository)(
      const ChartParams(btc, Timeframe.h1),
    );
    expect(result, Right<Failure, Object>(page));
  });

  test('LoadOlderCandles passes before', () async {
    when(() => repository.loadCandles(btc, Timeframe.d1, before: 42))
        .thenAnswer((_) async => const Left(ProviderFailure('x')));
    final result = await LoadOlderCandles(repository)(
      const OlderCandlesParams(btc, Timeframe.d1, before: 42),
    );
    expect(result.isLeft(), isTrue);
  });

  test('WatchLiveCandles forwards the stream', () async {
    when(() => repository.watchLive(btc, Timeframe.m1))
        .thenAnswer((_) => Stream.value(const Right(LiveDisconnected())));
    final values = await WatchLiveCandles(repository)(
      const ChartParams(btc, Timeframe.m1),
    ).toList();
    expect(values.single.getRight().toNullable(), const LiveDisconnected());
  });

  test('Get and Save last chart go to the repository', () async {
    const last = LastChart(id: btc, timeframe: Timeframe.h4, restore: true);
    when(repository.lastChart).thenAnswer((_) async => const Right(last));
    when(() => repository.saveLastChart(eth, Timeframe.m5))
        .thenAnswer((_) async => const Right(unit));
    expect(
      (await GetLastChart(repository)(const NoParams()))
          .getRight()
          .toNullable(),
      last,
    );
    expect(
      (await SaveLastChart(repository)(const ChartParams(eth, Timeframe.m5)))
          .isRight(),
      isTrue,
    );
  });
}
