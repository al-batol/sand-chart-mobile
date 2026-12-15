import 'dart:convert';
import 'dart:math' as math;
import 'dart:ui';

import 'package:sandchart_chart/src/drawings/coords.dart';
import 'package:sandchart_chart/src/drawings/geometry.dart';
import 'package:sandchart_chart/src/drawings/model.dart';
import 'package:sandchart_chart/src/drawings/tool_def.dart';
import 'package:sandchart_chart/src/drawings/tools/lines.dart' show barOpen;

// ---- Brush -----------------------------------------------------------------

/// Most points a stroke keeps (the engine's limit).
const int maxBrushPoints = 500;

class BrushGeom extends ToolGeom {
  BrushGeom(this.pts)
    : bounds = pts.isEmpty
          ? Rect.zero
          : pts
                .skip(1)
                .fold(
                  Rect.fromPoints(pts.first, pts.first),
                  (r, p) => r.expandToInclude(Rect.fromPoints(p, p)),
                );

  final List<Offset> pts;
  final Rect bounds;

  @override
  void paint(Canvas canvas, DrawLook look) {
    if (pts.isEmpty) return;
    final path = Path()..moveTo(pts.first.dx, pts.first.dy);
    for (final p in pts.skip(1)) {
      path.lineTo(p.dx, p.dy);
    }
    canvas.drawPath(
      dashed(path, look.dash, look.width),
      look.stroke
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool hitTest(Offset p, double tol) {
    if (!bounds.inflate(tol).contains(p)) return false;
    for (var i = 1; i < pts.length; i++) {
      if (distToSegment(p, pts[i - 1], pts[i]) <= tol) return true;
    }
    return false;
  }

  /// No reshaping: a stroke only moves.
  @override
  List<Offset> get handles => const [];

  @override
  List<Offset> get markers => pts.isEmpty ? const [] : [pts.first, pts.last];
}

/// A free-hand stroke: press, draw and release. Stays picked.
class BrushTool extends DrawingTool<BrushBody> {
  const BrushTool();

  @override
  ToolId get id => ToolId.brush;
  @override
  String get kind => 'brush';
  @override
  ToolGroup get group => ToolGroup.notes;
  @override
  int get clicks => 2;
  @override
  bool get stroke => true;
  @override
  bool get sticky => true;

  /// The finger's path, simplified on screen to at most [maxBrushPoints].
  @override
  BrushBody create(List<Anchor> points, DrawingCoords c) {
    if (points.length < 2) return BrushBody([points.first, points.first]);
    final pts = [for (final a in points) Offset(c.x(a.t), c.y(a.p))];
    final kept = simplifyToLimit(pts, maxBrushPoints);
    return BrushBody([for (final i in kept) points[i]]);
  }

  @override
  ToolGeom layout(BrushBody body, DrawingCoords c, PositionOutcome? _) =>
      BrushGeom([for (final a in body.points) Offset(c.x(a.t), c.y(a.p))]);

  @override
  BrushBody moveBy(BrushBody body, Mover m) =>
      BrushBody([for (final a in body.points) m.anchor(a)]);

  @override
  BrushBody moveHandle(BrushBody body, int index, Anchor a) => body;
}

// ---- Text label ------------------------------------------------------------

const int textMaxChars = 500;
const int textMaxLines = 8;

/// Font size factor of each text size (small, medium, large) over the label
/// style.
const List<double> textSizeFactors = [1, 1.2, 1.45];

/// Widest line of a label; a longer one wraps.
const double textMaxWidth = 320;

/// [text] as the engine takes it: plain line breaks, other control
/// characters as spaces, at most 8 lines and 500 characters.
String clampLabelText(String text) {
  final clean = text
      .replaceAll(RegExp('\r\n?'), '\n')
      .replaceAll(RegExp(r'[\x00-\x09\x0B-\x1F\x7F-\x9F]'), ' ');
  final lines = clean.split('\n').take(textMaxLines).join('\n');
  final runes = lines.runes.toList();
  return runes.length <= textMaxChars
      ? lines
      : String.fromCharCodes(runes.take(textMaxChars));
}

class TextGeom extends ToolGeom {
  TextGeom({required this.at, required this.text, required this.size});

  /// The label's top-left corner: the anchor.
  final Offset at;
  final String text;
  final int size;

  static const double _pad = 6;

  /// Measured on the first paint; estimated until then.
  Size _box = Size.zero;

  Rect get box => at & _box;

  @override
  void paint(Canvas canvas, DrawLook look) {
    final base = look.theme.labelStyle;
    final style = base.copyWith(
      color: look.color,
      fontSize: (base.fontSize ?? 12) * textSizeFactors[size.clamp(0, 2)],
    );
    final tp = layoutText(text, style, look.textScaler, maxWidth: textMaxWidth);
    _box = Size(tp.width + 2 * _pad, tp.height + 2 * _pad);
    pill(canvas, box, look.theme.background);
    tp
      ..paint(canvas, at + const Offset(_pad, _pad))
      ..dispose();
  }

  @override
  bool hitTest(Offset p, double tol) {
    final b = _box == Size.zero ? at & const Size(40, 24) : box;
    return b.inflate(tol).contains(p);
  }

  /// None: a label moves by its body.
  @override
  List<Offset> get handles => const [];
}

/// A label of a few lines at a point, on a pill in the drawing's colour.
class TextTool extends DrawingTool<TextBody> {
  const TextTool();

  @override
  ToolId get id => ToolId.text;
  @override
  String get kind => 'text';
  @override
  ToolGroup get group => ToolGroup.notes;
  @override
  int get clicks => 1;
  @override
  bool get hasWidth => false;
  @override
  bool get hasDash => false;

  @override
  TextBody create(List<Anchor> points, DrawingCoords c) =>
      TextBody(a: points.first, text: '');

  @override
  ToolGeom layout(TextBody body, DrawingCoords c, PositionOutcome? _) =>
      TextGeom(
        at: Offset(c.x(body.a.t), c.y(body.a.p)),
        text: body.text,
        size: body.size,
      );

  @override
  TextBody moveBy(TextBody body, Mover m) => body.copyWith(a: m.anchor(body.a));

  @override
  TextBody moveHandle(TextBody body, int index, Anchor a) => body;

  @override
  TextSpec get text => TextSpec(
    get: (b) => (b as TextBody).text,
    set: (b, t) => (b as TextBody).copyWith(text: t),
    max: textMaxChars,
    count: (t) => t.runes.length,
    limit: clampLabelText,
  );
}

// ---- Note on a bar ---------------------------------------------------------

/// Longest note in UTF-8 bytes (the engine's limit).
const int noteMaxBytes = 2000;

int noteBytes(String text) => utf8.encode(text).length;

/// [text] cut to at most [max] UTF-8 bytes, at whole characters.
String clampNoteText(String text, [int max = noteMaxBytes]) {
  if (noteBytes(text) <= max) return text;
  final out = StringBuffer();
  var bytes = 0;
  for (final r in text.runes) {
    final ch = String.fromCharCode(r);
    final n = noteBytes(ch);
    if (bytes + n > max) break;
    bytes += n;
    out.write(ch);
  }
  return out.toString();
}

class NoteGeom extends ToolGeom {
  NoteGeom(this.at);

  final Offset at;

  static const double radius = 5;

  @override
  void paint(Canvas canvas, DrawLook look) {
    canvas
      ..drawCircle(at, radius, look.fill)
      ..drawCircle(
        at,
        radius,
        Paint()
          ..color = look.theme.background
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5,
      );
  }

  @override
  bool hitTest(Offset p, double tol) => (p - at).distance <= radius + tol;

  @override
  List<Offset> get handles => const [];
}

/// A note on a bar: a dot above the bar's high, its text in an editor.
class NoteTool extends DrawingTool<NoteBody> {
  const NoteTool();

  static const double _aboveHigh = 12;

  @override
  ToolId get id => ToolId.note;
  @override
  String get kind => 'note';
  @override
  ToolGroup get group => ToolGroup.notes;
  @override
  int get clicks => 1;
  @override
  bool get hasWidth => false;
  @override
  bool get hasDash => false;

  @override
  NoteBody create(List<Anchor> points, DrawingCoords c) =>
      NoteBody(t: barOpen(c, points.first.t), text: '');

  /// On the bar that contains `t` (on another timeframe too); at the top when
  /// that bar is not loaded.
  @override
  ToolGeom layout(NoteBody body, DrawingCoords c, PositionOutcome? _) {
    final idx = c.index(body.t);
    final i = idx.isNaN ? -1 : (idx + 1e-9).floor();
    final ohlc = c.ohlc;
    final high = ohlc != null && i >= 0 && i < c.count ? ohlc(i).$2 : null;
    return NoteGeom(
      Offset(
        idx.isNaN ? c.x(body.t) : c.frame.indexToX(i),
        high == null
            ? NoteGeom.radius + 4
            : math.max(NoteGeom.radius + 2, c.y(high) - _aboveHigh),
      ),
    );
  }

  @override
  NoteBody moveBy(NoteBody body, Mover m) =>
      NoteBody(t: m.anchor(Anchor(body.t, 1)).t, text: body.text);

  @override
  NoteBody moveHandle(NoteBody body, int index, Anchor a) => body;

  @override
  TextSpec get text => TextSpec(
    get: (b) => (b as NoteBody).text,
    set: (b, t) => NoteBody(t: (b as NoteBody).t, text: t),
    max: noteMaxBytes,
    count: noteBytes,
    limit: clampNoteText,
  );
}
