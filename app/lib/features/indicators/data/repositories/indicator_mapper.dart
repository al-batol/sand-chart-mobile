import 'package:sandchart_bridge/sandchart_bridge.dart';

import 'package:sandchart_mobile/features/indicators/domain/entities/chart_indicator.dart';
import 'package:sandchart_mobile/features/indicators/domain/entities/indicator.dart';
import 'package:sandchart_mobile/features/indicators/domain/entities/indicator_param.dart';

/// Bridge types to domain entities and back.
abstract final class IndicatorMapper {
  static ParamValue param(ParamValueDto d) => switch (d.kind) {
    ParamKindDto.int => IntParam(d.intValue ?? 0),
    ParamKindDto.float => DecimalParam(d.floatValue ?? 0),
    ParamKindDto.boolean => ToggleParam(d.boolValue ?? false),
    ParamKindDto.choice => ChoiceParam(d.choiceValue ?? ''),
  };

  static ParamValueDto paramToDto(ParamValue v) => switch (v) {
    IntParam(:final value) => ParamValueDto(
      kind: ParamKindDto.int,
      intValue: value,
    ),
    DecimalParam(:final value) => ParamValueDto(
      kind: ParamKindDto.float,
      floatValue: value,
    ),
    ToggleParam(:final value) => ParamValueDto(
      kind: ParamKindDto.boolean,
      boolValue: value,
    ),
    ChoiceParam(:final value) => ParamValueDto(
      kind: ParamKindDto.choice,
      choiceValue: value,
    ),
  };

  static ParamSpec spec(ParamSpecDto d) => ParamSpec(
    id: d.id,
    label: d.label,
    type: switch (d.kind) {
      ParamKindDto.int => ParamType.integer,
      ParamKindDto.float => ParamType.decimal,
      ParamKindDto.boolean => ParamType.toggle,
      ParamKindDto.choice => ParamType.choice,
    },
    defaultValue: param(d.defaultValue),
    minInt: d.minInt,
    maxInt: d.maxInt,
    minDecimal: d.minFloat,
    maxDecimal: d.maxFloat,
    choices: d.choices,
  );

  static SeriesSpec series(SeriesSpecDto d) => SeriesSpec(
    id: d.id,
    label: d.label,
    type: switch (d.kind) {
      SeriesKindDto.line => SeriesType.line,
      SeriesKindDto.histogram => SeriesType.histogram,
      SeriesKindDto.markers => SeriesType.markers,
      SeriesKindDto.band => SeriesType.band,
    },
    pane: d.pane == PaneDto.own ? SeriesPane.own : SeriesPane.price,
    color: d.color,
    bandFrom: d.bandFrom,
    bandTo: d.bandTo,
  );

  static IndicatorMeta meta(IndicatorMetaDto d) => IndicatorMeta(
    id: d.id,
    name: d.name,
    version: d.version,
    description: d.description,
    params: d.params.map(spec).toList(),
    series: d.series.map(series).toList(),
  );

  static IndicatorDefinition definition(IndicatorInfoDto d) =>
      IndicatorDefinition(
        meta: meta(d.meta),
        builtin: d.builtin,
        repaints: d.repaints,
      );

  static IndicatorCatalog catalog(IndicatorListDto d) => IndicatorCatalog(
    indicators: d.indicators.map(definition).toList(),
    failed: [
      for (final f in d.failed)
        FailedIndicator(id: f.id, builtin: f.builtin, error: f.error),
    ],
    error: d.error,
  );

  static IndicatorInspection inspection(InspectionDto d) =>
      IndicatorInspection(meta: meta(d.meta), replaces: d.replaces);

  static ChartIndicator instance(IndicatorInstanceDto d) => ChartIndicator(
    instance: d.instance,
    moduleId: d.moduleId,
    params: {for (final p in d.params) p.name: param(p.value)},
    colors: {for (final c in d.colors) c.series: c.color},
    hidden: d.hidden,
  );

  static IndicatorInstanceDto instanceToDto(ChartIndicator i) =>
      IndicatorInstanceDto(
        instance: i.instance,
        moduleId: i.moduleId,
        params: [
          for (final MapEntry(:key, :value) in i.params.entries)
            NamedParamDto(name: key, value: paramToDto(value)),
        ],
        colors: [
          for (final MapEntry(:key, :value) in i.colors.entries)
            SeriesColorDto(series: key, color: value),
        ]..sort((a, b) => a.series.compareTo(b.series)),
        hidden: i.hidden,
      );

  static IndicatorResult result(IndicatorResultDto d) => IndicatorResult(
    instance: d.instance,
    error: d.error,
    firstTime: d.firstTime,
    lastTime: d.lastTime,
    log: d.log,
    series: [
      for (final s in d.series)
        ComputedSeries(
          id: s.id,
          values: s.values,
          markers: [
            for (final m in s.markers)
              IndicatorMarker(
                index: m.index,
                shape: switch (m.shape) {
                  MarkerShapeDto.up => MarkerShape.up,
                  MarkerShapeDto.down => MarkerShape.down,
                  MarkerShapeDto.dot => MarkerShape.dot,
                },
                text: m.text,
              ),
          ],
        ),
    ],
  );
}
