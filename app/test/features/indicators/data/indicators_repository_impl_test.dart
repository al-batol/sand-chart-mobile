import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sandchart_bridge/sandchart_bridge.dart';

import 'package:sandchart_mobile/core/error/failures.dart';
import 'package:sandchart_mobile/features/chart/domain/entities/instrument.dart';
import 'package:sandchart_mobile/features/chart/domain/entities/timeframe.dart';
import 'package:sandchart_mobile/features/indicators/data/datasources/indicators_engine_data_source.dart';
import 'package:sandchart_mobile/features/indicators/data/repositories/indicator_mapper.dart';
import 'package:sandchart_mobile/features/indicators/data/repositories/indicators_repository_impl.dart';
import 'package:sandchart_mobile/features/indicators/domain/entities/chart_indicator.dart';
import 'package:sandchart_mobile/features/indicators/domain/entities/indicator.dart';
import 'package:sandchart_mobile/features/indicators/domain/entities/indicator_param.dart';

import '../fixtures.dart';

class _MockSource extends Mock implements IndicatorsDataSource {}

ParamValueDto _int(int v) => ParamValueDto(kind: ParamKindDto.int, intValue: v);

const _periodDto = ParamSpecDto(
  id: 'period',
  label: 'Period',
  kind: ParamKindDto.int,
  minInt: 1,
  maxInt: 500,
  choices: [],
  defaultValue: ParamValueDto(kind: ParamKindDto.int, intValue: 14),
);

const _rsiDto = IndicatorMetaDto(
  id: 'builtin.rsi',
  name: 'RSI',
  version: '1.0.0',
  description: 'Relative strength index',
  params: [_periodDto],
  series: [
    SeriesSpecDto(
      id: 'rsi',
      label: 'RSI',
      kind: SeriesKindDto.line,
      pane: PaneDto.own,
      color: 4,
    ),
  ],
);

void main() {
  late _MockSource source;
  late IndicatorsRepositoryImpl repo;

  setUpAll(() {
    registerFallbackValue(Uint8List(0));
    registerFallbackValue(<IndicatorInstanceDto>[]);
  });

  setUp(() {
    source = _MockSource();
    repo = IndicatorsRepositoryImpl.withIds(source, () => 'fixed');
  });

  group('IndicatorMapper', () {
    test('meta, params and series', () {
      expect(IndicatorMapper.meta(_rsiDto), rsiMeta);
    });

    test('every param kind round trips', () {
      for (final v in const [
        IntParam(-2),
        DecimalParam(1.5),
        ToggleParam(true),
        ChoiceParam('close'),
      ]) {
        expect(IndicatorMapper.param(IndicatorMapper.paramToDto(v)), v);
      }
    });

    test('ranges and choices', () {
      final s = IndicatorMapper.spec(
        const ParamSpecDto(
          id: 'k',
          label: 'K',
          kind: ParamKindDto.float,
          minFloat: 0.5,
          maxFloat: 4,
          choices: [],
          defaultValue: ParamValueDto(kind: ParamKindDto.float, floatValue: 2),
        ),
      );
      expect(s.type, ParamType.decimal);
      expect((s.minDecimal, s.maxDecimal), (0.5, 4.0));
      expect(s.defaultValue, const DecimalParam(2));
    });

    test('bands keep their two lines', () {
      final s = IndicatorMapper.series(
        const SeriesSpecDto(
          id: 'fill',
          label: 'Fill',
          kind: SeriesKindDto.band,
          bandFrom: 'upper',
          bandTo: 'lower',
          pane: PaneDto.price,
          color: 2,
        ),
      );
      expect(s.type, SeriesType.band);
      expect((s.bandFrom, s.bandTo), ('upper', 'lower'));
      expect(s.pane, SeriesPane.price);
    });

    test('instances round trip, colours sorted', () {
      const item = ChartIndicator(
        instance: 'i',
        moduleId: 'builtin.macd',
        params: {'fast': IntParam(12)},
        colors: {'signal': 2, 'macd': 1},
        hidden: true,
      );
      final dto = IndicatorMapper.instanceToDto(item);
      expect(dto.colors.map((c) => c.series), ['macd', 'signal']);
      expect(IndicatorMapper.instance(dto), item);
    });

    test('results with values, markers and errors', () {
      final r = IndicatorMapper.result(
        IndicatorResultDto(
          instance: 'i',
          firstTime: 10,
          lastTime: 20,
          log: 'hi',
          series: [
            SeriesOutDto(
              id: 'v',
              values: Float64List.fromList([1, double.nan]),
              markers: const [],
            ),
            SeriesOutDto(
              id: 'm',
              values: Float64List(0),
              markers: const [
                MarkerDto(index: 1, shape: MarkerShapeDto.down, text: 'S'),
              ],
            ),
          ],
        ),
      );
      expect((r.firstTime, r.lastTime, r.log), (10, 20, 'hi'));
      expect(r.series[0].values[0], 1);
      expect(r.series[0].values[1], isNaN);
      expect(
        r.series[1].markers.single,
        const IndicatorMarker(index: 1, shape: MarkerShape.down, text: 'S'),
      );
      final failed = IndicatorMapper.result(
        const IndicatorResultDto(
          instance: 'x',
          error: 'out of fuel',
          firstTime: 0,
          lastTime: 0,
          series: [],
          log: '',
        ),
      );
      expect(failed.failed, isTrue);
    });
  });

  group('IndicatorsRepositoryImpl', () {
    test('catalog maps definitions and failures', () async {
      when(() => source.list()).thenAnswer(
        (_) async => const IndicatorListDto(
          indicators: [
            IndicatorInfoDto(meta: _rsiDto, builtin: true, repaints: false),
          ],
          failed: [FailedIndicatorDto(id: 'u.x', builtin: false, error: 'bad')],
        ),
      );
      final r = (await repo.catalog()).getRight().toNullable()!;
      expect(r.indicators.single, rsi);
      expect(r.failed.single.error, 'bad');
      expect(r.error, isNull);
    });

    test('engine errors become failures', () async {
      when(() => source.install(any())).thenThrow(
        const BridgeError(
          kind: BridgeErrorKind.invalidInput,
          message: 'not a component',
        ),
      );
      final r = await repo.install(Uint8List.fromList([1]));
      expect(
        r.getLeft().toNullable(),
        const InvalidInputFailure('not a component'),
      );
    });

    test('inspect passes the bytes', () async {
      final bytes = Uint8List.fromList([0, 97, 115, 109]);
      when(() => source.inspect(bytes)).thenAnswer(
        (_) async => const InspectionDto(meta: _rsiDto, replaces: '0.9.0'),
      );
      final r = (await repo.inspect(bytes)).getRight().toNullable()!;
      expect(r.replaces, '0.9.0');
      expect(r.meta, rsiMeta);
    });

    test('uninstall', () async {
      when(() => source.remove('u.x')).thenAnswer((_) async {});
      expect((await repo.uninstall('u.x')).isRight(), isTrue);
      verify(() => source.remove('u.x')).called(1);
    });

    test('chart indicators load and save', () async {
      when(() => source.chartIndicators()).thenAnswer(
        (_) async => [
          IndicatorInstanceDto(
            instance: 'i2',
            moduleId: 'builtin.rsi',
            params: [NamedParamDto(name: 'period', value: _int(14))],
            colors: const [SeriesColorDto(series: 'rsi', color: 3)],
            hidden: false,
          ),
        ],
      );
      expect((await repo.chartIndicators()).getRight().toNullable(), [rsi14]);

      when(() => source.setChartIndicators(any())).thenAnswer((_) async {});
      expect((await repo.saveChartIndicators([sma20, rsi14])).isRight(), true);
      final sent =
          verify(() => source.setChartIndicators(captureAny())).captured.single
              as List<IndicatorInstanceDto>;
      expect(sent.map((i) => i.instance), ['i1', 'i2']);
    });

    test(
      'compute sends source, symbol, timeframe code and first bar',
      () async {
        when(() => source.compute('binance', 'ETHUSDT', '4h', 99))
            .thenAnswer((_) async => const []);
        final r = await repo.compute(
          const InstrumentId.binance('ETHUSDT'),
          Timeframe.h4,
          99,
        );
        expect(r.getRight().toNullable(), isEmpty);
      },
    );

    test('new instance ids', () {
      expect(repo.newInstanceId(), 'fixed');
      final a = randomInstanceId();
      expect(a, matches(RegExp(r'^i-\d+-[A-Za-z0-9]{6}$')));
      expect(randomInstanceId(), isNot(a));
    });
  });
}
