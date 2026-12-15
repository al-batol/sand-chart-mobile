import 'package:equatable/equatable.dart';

import 'package:sandchart_mobile/features/chart/domain/entities/instrument.dart';

/// A drawing of one pair, as the engine stores it. It shows on every
/// timeframe of that pair.
///
/// The body is the engine's own JSON (`{"kind":"trend","a":{"t":..,"p":..},
/// ...}`, prices in ticks at [priceScale]); the domain stores and compares it
/// but never reads inside it: only the chart paints it.
final class Drawing extends Equatable {
  const Drawing({
    required this.id,
    required this.instrument,
    required this.priceScale,
    required this.bodyJson,
    this.color = 0,
    this.width = 2,
    this.dash = false,
    this.locked = false,
    this.hidden = false,
    this.z = 0,
    this.updatedAt = 0,
  });

  /// 1 to 64 characters from `A-Z`, `a-z`, `0-9`, `_` and `-`.
  final String id;
  final InstrumentId instrument;

  /// Price decimals of the ticks in [bodyJson].
  final int priceScale;
  final String bodyJson;

  /// Palette slot 0..7.
  final int color;

  /// Line width 1..4 logical px.
  final int width;
  final bool dash;
  final bool locked;
  final bool hidden;

  /// Paint order, lowest first.
  final int z;

  /// Ms since the epoch, set by the engine on save.
  final int updatedAt;

  Drawing copyWith({
    String? bodyJson,
    int? priceScale,
    int? color,
    int? width,
    bool? dash,
    bool? locked,
    bool? hidden,
    int? z,
    int? updatedAt,
  }) => Drawing(
    id: id,
    instrument: instrument,
    priceScale: priceScale ?? this.priceScale,
    bodyJson: bodyJson ?? this.bodyJson,
    color: color ?? this.color,
    width: width ?? this.width,
    dash: dash ?? this.dash,
    locked: locked ?? this.locked,
    hidden: hidden ?? this.hidden,
    z: z ?? this.z,
    updatedAt: updatedAt ?? this.updatedAt,
  );

  /// The same drawing ignoring when it was saved: an edit compares by this.
  bool sameAs(Drawing other) =>
      copyWith(updatedAt: 0) == other.copyWith(updatedAt: 0);

  @override
  List<Object?> get props => [
    id,
    instrument,
    priceScale,
    bodyJson,
    color,
    width,
    dash,
    locked,
    hidden,
    z,
    updatedAt,
  ];
}

/// One change of a user action: a new drawing (`before` null), an edit, or a
/// delete (`after` null).
final class DrawingEdit extends Equatable {
  const DrawingEdit({this.before, this.after})
    : assert(before != null || after != null, 'an edit changes something');

  final Drawing? before;
  final Drawing? after;

  String get id => (after ?? before)!.id;

  /// The edit that takes this one back.
  DrawingEdit get inverse => DrawingEdit(before: after, after: before);

  @override
  List<Object?> get props => [before, after];
}

/// One undo step: every edit of one user action, stored all or none.
typedef DrawingStep = List<DrawingEdit>;

/// The step that takes [step] back.
DrawingStep inverseOf(DrawingStep step) => [
  for (final e in step.reversed) e.inverse,
];
