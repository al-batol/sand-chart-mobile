import 'package:equatable/equatable.dart';

import 'package:sandchart_mobile/features/indicators/domain/entities/indicator_param.dart';

/// How an output series is drawn.
enum SeriesType { line, histogram, markers, band }

/// Where an output series is drawn: over the candles or in its own pane.
enum SeriesPane { price, own }

/// One output series a module declares. [color] is a palette slot, 0..7.
final class SeriesSpec extends Equatable {
  const SeriesSpec({
    required this.id,
    required this.label,
    required this.type,
    required this.pane,
    required this.color,
    this.bandFrom,
    this.bandTo,
  });

  final String id;
  final String label;
  final SeriesType type;
  final SeriesPane pane;
  final int color;

  /// For a [SeriesType.band]: the two line series it fills between.
  final String? bandFrom;
  final String? bandTo;

  @override
  List<Object?> get props => [id, label, type, pane, color, bandFrom, bandTo];
}

/// What a module declares about itself.
final class IndicatorMeta extends Equatable {
  const IndicatorMeta({
    required this.id,
    required this.name,
    required this.version,
    required this.description,
    required this.params,
    required this.series,
  });

  final String id;
  final String name;
  final String version;
  final String description;
  final List<ParamSpec> params;
  final List<SeriesSpec> series;

  /// Whether any series needs a pane of its own.
  bool get hasOwnPane => series.any((s) => s.pane == SeriesPane.own);

  ParamSpec? param(String id) {
    for (final p in params) {
      if (p.id == id) return p;
    }
    return null;
  }

  @override
  List<Object?> get props => [id, name, version, description, params, series];
}

/// An indicator the user can add: built in or installed from a `.wasm` file.
final class IndicatorDefinition extends Equatable {
  const IndicatorDefinition({
    required this.meta,
    required this.builtin,
    required this.repaints,
  });

  final IndicatorMeta meta;
  final bool builtin;

  /// Earlier values changed when later bars arrived in the install check:
  /// its past signals are not what it showed live.
  final bool repaints;

  String get id => meta.id;

  @override
  List<Object?> get props => [meta, builtin, repaints];
}

/// A module that could not be loaded. Its chart indicators stay stored and
/// come back once it loads again.
final class FailedIndicator extends Equatable {
  const FailedIndicator({
    required this.id,
    required this.builtin,
    required this.error,
  });

  final String id;
  final bool builtin;

  /// The engine's English message.
  final String error;

  @override
  List<Object?> get props => [id, builtin, error];
}

/// Everything that can be added, what failed to load, and why the indicator
/// service could not work at all (null when it works).
final class IndicatorCatalog extends Equatable {
  const IndicatorCatalog({
    required this.indicators,
    this.failed = const [],
    this.error,
  });

  final List<IndicatorDefinition> indicators;
  final List<FailedIndicator> failed;
  final String? error;

  IndicatorDefinition? byId(String id) {
    for (final d in indicators) {
      if (d.id == id) return d;
    }
    return null;
  }

  @override
  List<Object?> get props => [indicators, failed, error];
}

/// A checked `.wasm` file before it is installed.
final class IndicatorInspection extends Equatable {
  const IndicatorInspection({required this.meta, this.replaces});

  final IndicatorMeta meta;

  /// The version of the installed module with the same id, which installing
  /// replaces.
  final String? replaces;

  @override
  List<Object?> get props => [meta, replaces];
}
