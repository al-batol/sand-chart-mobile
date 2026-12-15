import 'package:flutter/foundation.dart';

/// The largest tick value the engine accepts (2^53 - 1).
const int maxTicks = 9007199254740991;

/// A point of a drawing: [t] in ms since the Unix epoch, [p] in price ticks.
///
/// Drawings are anchored by time and price, never by bar index, so they stay
/// put when older candles load and show on every timeframe.
@immutable
class Anchor {
  const Anchor(this.t, this.p);

  factory Anchor.fromJson(Object? json) {
    final m = json! as Map<String, Object?>;
    return Anchor(_int(m['t']), _int(m['p']));
  }

  final int t;
  final int p;

  Map<String, Object?> toJson() => {'t': t, 'p': p};

  Anchor copyWith({int? t, int? p}) => Anchor(t ?? this.t, p ?? this.p);

  @override
  bool operator ==(Object other) =>
      other is Anchor && other.t == t && other.p == p;

  @override
  int get hashCode => Object.hash(t, p);

  @override
  String toString() => 'Anchor($t, $p)';
}

int _int(Object? v) => (v! as num).toInt();
bool _bool(Object? v) => v as bool? ?? false;

/// Long or short position.
enum PositionSide { long, short }

/// What is drawn. JSON is `{"kind": "trend", ...}` with camelCase fields, the
/// format the engine stores and desktop sends (upstream `DrawingBody`).
@immutable
sealed class DrawingBody {
  const DrawingBody();

  /// The body from its JSON; `null` for a kind this version cannot draw (one
  /// written by a newer Sandchart). Throws on a malformed known kind.
  static DrawingBody? fromJson(Map<String, Object?> j) => switch (j['kind']) {
    'trend' => TrendBody(
      a: Anchor.fromJson(j['a']),
      b: Anchor.fromJson(j['b']),
      extendLeft: _bool(j['extendLeft']),
      extendRight: _bool(j['extendRight']),
      log: _bool(j['log']),
    ),
    'hline' => HlineBody(_int(j['p'])),
    'hray' => HrayBody(Anchor.fromJson(j['a'])),
    'vline' => VlineBody(_int(j['t'])),
    'channel' => ChannelBody(
      a: Anchor.fromJson(j['a']),
      b: Anchor.fromJson(j['b']),
      c: Anchor.fromJson(j['c']),
      extendLeft: _bool(j['extendLeft']),
      extendRight: _bool(j['extendRight']),
      mid: _bool(j['mid']),
      log: _bool(j['log']),
    ),
    'rect' => RectBody(
      a: Anchor.fromJson(j['a']),
      b: Anchor.fromJson(j['b']),
      extendRight: _bool(j['extendRight']),
    ),
    'fib' => FibBody(
      a: Anchor.fromJson(j['a']),
      b: Anchor.fromJson(j['b']),
      levels: [for (final l in j['levels']! as List) (l as num).toDouble()],
    ),
    'position' => PositionBody(
      side: j['side'] == 'short' ? PositionSide.short : PositionSide.long,
      entry: Anchor.fromJson(j['entry']),
      stop: _int(j['stop']),
      take: _int(j['take']),
      endT: _int(j['endT']),
    ),
    'brush' => BrushBody([
      for (final a in j['points']! as List) Anchor.fromJson(a),
    ]),
    'note' => NoteBody(t: _int(j['t']), text: j['text']! as String),
    'arrow' => ArrowBody(
      a: Anchor.fromJson(j['a']),
      b: Anchor.fromJson(j['b']),
    ),
    'text' => TextBody(
      a: Anchor.fromJson(j['a']),
      text: j['text']! as String,
      size: _int(j['size']),
    ),
    _ => null,
  };

  /// The engine's kind tag.
  String get kind;

  Map<String, Object?> toJson();

  @override
  bool operator ==(Object other) =>
      other is DrawingBody &&
      other.kind == kind &&
      _deepEquals(other.toJson(), toJson());

  @override
  int get hashCode => Object.hash(kind, toJson().toString());

  @override
  String toString() => '$kind${toJson()}';
}

bool _deepEquals(Object? a, Object? b) {
  if (a is Map && b is Map) {
    if (a.length != b.length) return false;
    for (final k in a.keys) {
      if (!b.containsKey(k) || !_deepEquals(a[k], b[k])) return false;
    }
    return true;
  }
  if (a is List && b is List) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (!_deepEquals(a[i], b[i])) return false;
    }
    return true;
  }
  return a == b;
}

/// A segment from [a] to [b]; a ray or a full line by its extend flags. [log]
/// makes it straight on the log scale (a new line takes the chart's scale).
final class TrendBody extends DrawingBody {
  const TrendBody({
    required this.a,
    required this.b,
    this.extendLeft = false,
    this.extendRight = false,
    this.log = false,
  });

  final Anchor a;
  final Anchor b;
  final bool extendLeft;
  final bool extendRight;
  final bool log;

  @override
  String get kind => 'trend';

  TrendBody copyWith({
    Anchor? a,
    Anchor? b,
    bool? extendLeft,
    bool? extendRight,
    bool? log,
  }) => TrendBody(
    a: a ?? this.a,
    b: b ?? this.b,
    extendLeft: extendLeft ?? this.extendLeft,
    extendRight: extendRight ?? this.extendRight,
    log: log ?? this.log,
  );

  @override
  Map<String, Object?> toJson() => {
    'kind': kind,
    'a': a.toJson(),
    'b': b.toJson(),
    'extendLeft': extendLeft,
    'extendRight': extendRight,
    if (log) 'log': true,
  };
}

/// A level across the whole plot.
final class HlineBody extends DrawingBody {
  const HlineBody(this.p);
  final int p;

  @override
  String get kind => 'hline';

  @override
  Map<String, Object?> toJson() => {'kind': kind, 'p': p};
}

/// A level from [a] on to the right.
final class HrayBody extends DrawingBody {
  const HrayBody(this.a);
  final Anchor a;

  @override
  String get kind => 'hray';

  @override
  Map<String, Object?> toJson() => {'kind': kind, 'a': a.toJson()};
}

/// A line across the plot at time [t].
final class VlineBody extends DrawingBody {
  const VlineBody(this.t);
  final int t;

  @override
  String get kind => 'vline';

  @override
  Map<String, Object?> toJson() => {'kind': kind, 't': t};
}

/// A parallel channel: the base line [a]-[b] and a parallel through [c].
final class ChannelBody extends DrawingBody {
  const ChannelBody({
    required this.a,
    required this.b,
    required this.c,
    this.extendLeft = false,
    this.extendRight = false,
    this.mid = true,
    this.log = false,
  });

  final Anchor a;
  final Anchor b;
  final Anchor c;
  final bool extendLeft;
  final bool extendRight;
  final bool mid;
  final bool log;

  @override
  String get kind => 'channel';

  ChannelBody copyWith({
    Anchor? a,
    Anchor? b,
    Anchor? c,
    bool? extendLeft,
    bool? extendRight,
    bool? mid,
    bool? log,
  }) => ChannelBody(
    a: a ?? this.a,
    b: b ?? this.b,
    c: c ?? this.c,
    extendLeft: extendLeft ?? this.extendLeft,
    extendRight: extendRight ?? this.extendRight,
    mid: mid ?? this.mid,
    log: log ?? this.log,
  );

  @override
  Map<String, Object?> toJson() => {
    'kind': kind,
    'a': a.toJson(),
    'b': b.toJson(),
    'c': c.toJson(),
    'extendLeft': extendLeft,
    'extendRight': extendRight,
    'mid': mid,
    if (log) 'log': true,
  };
}

/// A zone between two corners; it can run on to the right edge.
final class RectBody extends DrawingBody {
  const RectBody({required this.a, required this.b, this.extendRight = false});

  final Anchor a;
  final Anchor b;
  final bool extendRight;

  @override
  String get kind => 'rect';

  RectBody copyWith({Anchor? a, Anchor? b, bool? extendRight}) => RectBody(
    a: a ?? this.a,
    b: b ?? this.b,
    extendRight: extendRight ?? this.extendRight,
  );

  @override
  Map<String, Object?> toJson() => {
    'kind': kind,
    'a': a.toJson(),
    'b': b.toJson(),
    'extendRight': extendRight,
  };
}

/// Fibonacci levels of the move from [a] (level 1) to [b] (level 0).
final class FibBody extends DrawingBody {
  const FibBody({required this.a, required this.b, required this.levels});

  final Anchor a;
  final Anchor b;

  /// Ratios of the a-b range, within -5..5; 1 to 16 of them.
  final List<double> levels;

  @override
  String get kind => 'fib';

  FibBody copyWith({Anchor? a, Anchor? b, List<double>? levels}) =>
      FibBody(a: a ?? this.a, b: b ?? this.b, levels: levels ?? this.levels);

  @override
  Map<String, Object?> toJson() => {
    'kind': kind,
    'a': a.toJson(),
    'b': b.toJson(),
    'levels': levels,
  };
}

/// A long or short position: entry, stop, take and end time.
final class PositionBody extends DrawingBody {
  const PositionBody({
    required this.side,
    required this.entry,
    required this.stop,
    required this.take,
    required this.endT,
  });

  final PositionSide side;
  final Anchor entry;
  final int stop;
  final int take;
  final int endT;

  @override
  String get kind => 'position';

  bool get isLong => side == PositionSide.long;

  PositionBody copyWith({Anchor? entry, int? stop, int? take, int? endT}) =>
      PositionBody(
        side: side,
        entry: entry ?? this.entry,
        stop: stop ?? this.stop,
        take: take ?? this.take,
        endT: endT ?? this.endT,
      );

  /// The engine's rules: long stop < entry < take, short take < entry < stop,
  /// the end after the entry.
  bool get isValid {
    final p = entry.p;
    final ordered = isLong ? stop < p && p < take : take < p && p < stop;
    return ordered &&
        endT > entry.t &&
        [p, stop, take].every((v) => v.abs() <= maxTicks);
  }

  @override
  Map<String, Object?> toJson() => {
    'kind': kind,
    'side': side.name,
    'entry': entry.toJson(),
    'stop': stop,
    'take': take,
    'endT': endT,
  };
}

/// A free-hand stroke of 2 to 500 points.
final class BrushBody extends DrawingBody {
  const BrushBody(this.points);
  final List<Anchor> points;

  @override
  String get kind => 'brush';

  @override
  Map<String, Object?> toJson() => {
    'kind': kind,
    'points': [for (final a in points) a.toJson()],
  };
}

/// A note on the bar that opens at [t].
final class NoteBody extends DrawingBody {
  const NoteBody({required this.t, required this.text});
  final int t;
  final String text;

  @override
  String get kind => 'note';

  @override
  Map<String, Object?> toJson() => {'kind': kind, 't': t, 'text': text};
}

/// An arrow from [a] to its head at [b].
final class ArrowBody extends DrawingBody {
  const ArrowBody({required this.a, required this.b});
  final Anchor a;
  final Anchor b;

  @override
  String get kind => 'arrow';

  @override
  Map<String, Object?> toJson() => {
    'kind': kind,
    'a': a.toJson(),
    'b': b.toJson(),
  };
}

/// A label at [a]: 1 to 500 characters, at most 8 lines, [size] 0 to 2.
final class TextBody extends DrawingBody {
  const TextBody({required this.a, required this.text, this.size = 1});
  final Anchor a;
  final String text;
  final int size;

  @override
  String get kind => 'text';

  TextBody copyWith({Anchor? a, String? text, int? size}) => TextBody(
    a: a ?? this.a,
    text: text ?? this.text,
    size: size ?? this.size,
  );

  @override
  Map<String, Object?> toJson() => {
    'kind': kind,
    'a': a.toJson(),
    'text': text,
    'size': size,
  };
}

/// How a drawing looks: a palette slot, a width and dashes.
@immutable
class DrawingStyle {
  const DrawingStyle({this.color = 0, this.width = 2, this.dash = false});

  /// Palette slots and widths the engine takes.
  static const int slots = 8;
  static const int maxWidth = 4;

  /// Palette slot 0..7.
  final int color;

  /// Line width in logical px, 1..4.
  final int width;
  final bool dash;

  DrawingStyle copyWith({int? color, int? width, bool? dash}) => DrawingStyle(
    color: color ?? this.color,
    width: width ?? this.width,
    dash: dash ?? this.dash,
  );

  @override
  bool operator ==(Object other) =>
      other is DrawingStyle &&
      other.color == color &&
      other.width == width &&
      other.dash == dash;

  @override
  int get hashCode => Object.hash(color, width, dash);
}

/// A drawing on the chart: what the chart paints and edits.
@immutable
class ChartDrawing {
  const ChartDrawing({
    required this.id,
    required this.body,
    this.style = const DrawingStyle(),
    this.locked = false,
    this.hidden = false,
    this.z = 0,
  });

  final String id;
  final DrawingBody body;
  final DrawingStyle style;

  /// Can be selected, styled and deleted, but not moved or reshaped.
  final bool locked;

  /// Not painted and not hit-tested.
  final bool hidden;

  /// Paint order, lowest first.
  final int z;

  ChartDrawing copyWith({
    DrawingBody? body,
    DrawingStyle? style,
    bool? locked,
    bool? hidden,
    int? z,
  }) => ChartDrawing(
    id: id,
    body: body ?? this.body,
    style: style ?? this.style,
    locked: locked ?? this.locked,
    hidden: hidden ?? this.hidden,
    z: z ?? this.z,
  );

  @override
  bool operator ==(Object other) =>
      other is ChartDrawing &&
      other.id == id &&
      other.body == body &&
      other.style == style &&
      other.locked == locked &&
      other.hidden == hidden &&
      other.z == z;

  @override
  int get hashCode => Object.hash(id, body, style, locked, hidden, z);

  @override
  String toString() => 'ChartDrawing($id, $body)';
}

enum PositionStatus { open, take, stop }

/// The engine's result for a stored position on the timeframe on screen.
@immutable
class PositionOutcome {
  const PositionOutcome({
    required this.status,
    this.exitTime,
    this.ambiguous = false,
    this.r = 0,
  });

  final PositionStatus status;

  /// Open time of the bar that decided it; null while open.
  final int? exitTime;

  /// That bar touched both the stop and the take (counted as a stop).
  final bool ambiguous;

  /// Result in R.
  final double r;

  @override
  bool operator ==(Object other) =>
      other is PositionOutcome &&
      other.status == status &&
      other.exitTime == exitTime &&
      other.ambiguous == ambiguous &&
      other.r == r;

  @override
  int get hashCode => Object.hash(status, exitTime, ambiguous, r);
}
