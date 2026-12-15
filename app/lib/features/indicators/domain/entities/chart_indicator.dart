import 'dart:typed_data';

import 'package:equatable/equatable.dart';

import 'package:sandchart_mobile/features/indicators/domain/entities/indicator_param.dart';

/// One indicator on the chart: a module with parameter values, colours per
/// series and a visibility switch. The engine stores the list, shared by
/// every pair and timeframe, as desktop does.
final class ChartIndicator extends Equatable {
  const ChartIndicator({
    required this.instance,
    required this.moduleId,
    this.params = const {},
    this.colors = const {},
    this.hidden = false,
  });

  /// Made by the app, unique in the list.
  final String instance;
  final String moduleId;

  /// Parameter id to value. A missing one takes the module's default.
  final Map<String, ParamValue> params;

  /// Series id to palette slot (0..7), when the user changed it.
  final Map<String, int> colors;
  final bool hidden;

  ChartIndicator copyWith({
    Map<String, ParamValue>? params,
    Map<String, int>? colors,
    bool? hidden,
  }) => ChartIndicator(
    instance: instance,
    moduleId: moduleId,
    params: params ?? this.params,
    colors: colors ?? this.colors,
    hidden: hidden ?? this.hidden,
  );

  @override
  List<Object?> get props => [instance, moduleId, params, colors, hidden];
}

enum MarkerShape { up, down, dot }

/// A mark at one bar; [index] counts from the result's first bar.
final class IndicatorMarker extends Equatable {
  const IndicatorMarker({required this.index, required this.shape, this.text});

  final int index;
  final MarkerShape shape;
  final String? text;

  @override
  List<Object?> get props => [index, shape, text];
}

/// One computed series: [values] (one per bar, NaN for a gap; empty for a
/// band) or [markers].
final class ComputedSeries extends Equatable {
  ComputedSeries({
    required this.id,
    Float64List? values,
    this.markers = const [],
  }) : values = values ?? Float64List(0);

  final String id;
  final Float64List values;
  final List<IndicatorMarker> markers;

  @override
  List<Object?> get props => [id, values, markers];
}

/// What one visible chart indicator computed over the bars from [firstTime]
/// to [lastTime] (open times, ms), or the module's [error].
final class IndicatorResult extends Equatable {
  const IndicatorResult({
    required this.instance,
    this.error,
    this.firstTime = 0,
    this.lastTime = 0,
    this.series = const [],
    this.log = '',
  });

  final String instance;
  final String? error;
  final int firstTime;
  final int lastTime;
  final List<ComputedSeries> series;

  /// What the module printed, for a debug view.
  final String log;

  bool get failed => error != null;

  @override
  List<Object?> get props => [
    instance,
    error,
    firstTime,
    lastTime,
    series,
    log,
  ];
}
