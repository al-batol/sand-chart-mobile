import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sandchart_bridge/sandchart_bridge.dart';

import 'package:sandchart_mobile/core/error/failures.dart';
import 'package:sandchart_mobile/features/chart/domain/entities/timeframe.dart';
import 'package:sandchart_mobile/features/drawings/data/datasources/drawings_engine_data_source.dart';
import 'package:sandchart_mobile/features/drawings/data/repositories/drawing_mapper.dart';
import 'package:sandchart_mobile/features/drawings/data/repositories/drawings_repository_impl.dart';
import 'package:sandchart_mobile/features/drawings/domain/entities/position_result.dart';

import '../fixtures.dart';

class _MockSource extends Mock implements DrawingsDataSource;

void main() {
  late _MockSource source;
  late DrawingsRepositoryImpl repository;

  setUp(() {
    source = _MockSource();
    repository = DrawingsRepositoryImpl(source);
  });

  test('a drawing survives the round trip through its DTO', () {
    final d = hline('d1', p: 4242, z: 3, color: 5);
    final dto = DrawingMapper.toDto(d);
    expect(dto.source, 'binance');
    expect(dto.symbol, 'BTCUSDT');
    expect(dto.bodyJson, d.bodyJson);
    expect(DrawingMapper.fromDto(dto), d);
  });

  test("lists the pair's drawings", () async {
    when(() => source.list('binance', 'BTCUSDT'))
        .thenAnswer((_) async => [DrawingMapper.toDto(hline('d1'))]);
    final r = await repository.list(btc);
    expect(r.getOrElse((_) => []), [hline('d1')]);
  });

  test('saves and returns what the engine stored', () async {
    final stored = DrawingMapper.toDto(hline('d1'));
    when(() => source.save(any())).thenAnswer((_) async => [stored]);
    final r = await repository.save([hline('d1')]);
    expect(r.getOrElse((_) => []), [hline('d1')]);
  });

  test('maps a refused drawing to an invalid input failure', () async {
    when(() => source.save(any())).thenThrow(
      const BridgeError(kind: BridgeErrorKind.invalidInput, message: 'body'),
    );
    final r = await repository.save([hline('d1')]);
    expect(r.getLeft().toNullable(), isA<InvalidInputFailure>());
  });

  test('maps a storage error on delete', () async {
    when(() => source.delete(['d1'])).thenThrow(
      const BridgeError(kind: BridgeErrorKind.storage, message: 'disk'),
    );
    final r = await repository.delete(['d1']);
    expect(r.getLeft().toNullable(), isA<StorageFailure>());
  });

  test('sends positions and maps their outcomes', () async {
    const q = PositionQuery(
      drawingId: 'p1',
      long: false,
      entryTime: 1,
      entryPrice: 100,
      stop: 110,
      take: 80,
      endTime: 2,
    );
    when(() => source.outcomes('binance', 'BTCUSDT', '4h', any())).thenAnswer(
      (_) async => [
        const PositionOutcomeDto(
          drawingId: 'p1',
          status: PositionStatusDto.take,
          exitTime: 5,
          ambiguous: true,
          r: 2,
        ),
      ],
    );
    final r = await repository.positionOutcomes(btc, Timeframe.h4, [q]);
    expect(r.getOrElse((_) => []), const [
      PositionResult(
        drawingId: 'p1',
        status: PositionResultStatus.take,
        exitTime: 5,
        ambiguous: true,
        r: 2,
      ),
    ]);
    final sent =
        verify(() => source.outcomes('binance', 'BTCUSDT', '4h', captureAny()))
                .captured
                .single
            as List<PositionDto>;
    expect(sent.single.side, PositionSideDto.short);
    expect(sent.single.stop, 110);
  });

  setUpAll(() {
    registerFallbackValue(<DrawingDto>[]);
    registerFallbackValue(<PositionDto>[]);
  });
}
