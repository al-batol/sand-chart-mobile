import 'package:sandchart_mobile/features/indicators/domain/entities/chart_indicator.dart';
import 'package:sandchart_mobile/features/indicators/domain/entities/indicator.dart';
import 'package:sandchart_mobile/features/indicators/domain/entities/indicator_param.dart';

const periodSpec = ParamSpec(
  id: 'period',
  label: 'Period',
  type: ParamType.integer,
  defaultValue: IntParam(14),
  minInt: 1,
  maxInt: 500,
);

const sourceSpec = ParamSpec(
  id: 'source',
  label: 'Source',
  type: ParamType.choice,
  defaultValue: ChoiceParam('close'),
  choices: ['open', 'close'],
);

const smaMeta = IndicatorMeta(
  id: 'builtin.sma',
  name: 'SMA',
  version: '1.0.0',
  description: 'Simple moving average',
  params: [periodSpec, sourceSpec],
  series: [
    SeriesSpec(
      id: 'sma',
      label: 'SMA',
      type: SeriesType.line,
      pane: SeriesPane.price,
      color: 1,
    ),
  ],
);

const rsiMeta = IndicatorMeta(
  id: 'builtin.rsi',
  name: 'RSI',
  version: '1.0.0',
  description: 'Relative strength index',
  params: [periodSpec],
  series: [
    SeriesSpec(
      id: 'rsi',
      label: 'RSI',
      type: SeriesType.line,
      pane: SeriesPane.own,
      color: 4,
    ),
  ],
);

const customMeta = IndicatorMeta(
  id: 'egate.mtf',
  name: 'eGate MTF',
  version: '1.9.0',
  description: 'Custom',
  params: [],
  series: [
    SeriesSpec(
      id: 'buy',
      label: 'Buy',
      type: SeriesType.markers,
      pane: SeriesPane.price,
      color: 2,
    ),
  ],
);

const sma = IndicatorDefinition(meta: smaMeta, builtin: true, repaints: false);
const rsi = IndicatorDefinition(meta: rsiMeta, builtin: true, repaints: false);
const custom = IndicatorDefinition(
  meta: customMeta,
  builtin: false,
  repaints: true,
);

const catalog = IndicatorCatalog(indicators: [sma, rsi, custom]);

const sma20 = ChartIndicator(
  instance: 'i1',
  moduleId: 'builtin.sma',
  params: {'period': IntParam(20), 'source': ChoiceParam('close')},
);

const rsi14 = ChartIndicator(
  instance: 'i2',
  moduleId: 'builtin.rsi',
  params: {'period': IntParam(14)},
  colors: {'rsi': 3},
);
