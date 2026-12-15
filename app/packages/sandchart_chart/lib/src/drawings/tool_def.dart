import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

import 'package:sandchart_chart/src/drawings/coords.dart';
import 'package:sandchart_chart/src/drawings/model.dart';

/// A tool in the palette: one per drawing kind, except the position (long or
/// short) and the trend line (also a ray or an extended line).
enum ToolId {
  trend,
  ray,
  extended,
  hline,
  hray,
  vline,
  channel,
  fib,
  rect,
  long,
  short,
  text,
  arrow,
  note,
  brush,
}

/// Palette groups, top to bottom.
enum ToolGroup { lines, fib, zones, positions, notes }

/// Words the chart paints on drawings. The app passes them localised.
@immutable
class DrawingLabels {
  const DrawingLabels({
    this.take = 'Take',
    this.stop = 'Stop',
    this.rr = 'RR',
    this.open = 'Open',
  });

  final String take;
  final String stop;
  final String rr;

  /// The badge of a position that is still open.
  final String open;

  @override
  bool operator ==(Object other) =>
      other is DrawingLabels &&
      other.take == take &&
      other.stop == stop &&
      other.rr == rr &&
      other.open == open;

  @override
  int get hashCode => Object.hash(take, stop, rr, open);
}

/// Colours and text of the drawing layer, built by the app from its theme.
@immutable
class DrawingTheme {
  const DrawingTheme({
    required this.palette,
    required this.background,
    required this.foreground,
    required this.up,
    required this.down,
    required this.positionProfit,
    required this.positionRisk,
    required this.labelStyle,
    required this.handleSize,
    this.labels = const DrawingLabels(),
  });

  /// Eight colours by slot.
  final List<Color> palette;

  /// The chart ground: pills behind text.
  final Color background;
  final Color foreground;
  final Color up;
  final Color down;
  final Color positionProfit;
  final Color positionRisk;

  /// Labels on drawings (size is scaled for text labels).
  final TextStyle labelStyle;

  /// Diameter of a drawn handle in logical px.
  final double handleSize;
  final DrawingLabels labels;

  Color color(int slot) => palette[slot % palette.length];

  @override
  bool operator ==(Object other) =>
      other is DrawingTheme &&
      listEquals(other.palette, palette) &&
      other.background == background &&
      other.foreground == foreground &&
      other.up == up &&
      other.down == down &&
      other.positionProfit == positionProfit &&
      other.positionRisk == positionRisk &&
      other.labelStyle == labelStyle &&
      other.handleSize == handleSize &&
      other.labels == labels;

  @override
  int get hashCode => Object.hash(
    Object.hashAll(palette),
    background,
    foreground,
    up,
    down,
    positionProfit,
    positionRisk,
    labelStyle,
    handleSize,
    labels,
  );
}

/// What a tool paints with: the drawing's resolved style.
class DrawLook {
  const DrawLook({
    required this.color,
    required this.width,
    required this.dash,
    required this.theme,
    required this.textScaler,
  });

  final Color color;
  final double width;
  final bool dash;
  final DrawingTheme theme;
  final TextScaler textScaler;

  /// A stroke paint in the drawing's colour and width.
  Paint get stroke => Paint()
    ..color = color
    ..strokeWidth = width
    ..style = PaintingStyle.stroke
    ..isAntiAlias = true;

  Paint get fill => Paint()
    ..color = color
    ..style = PaintingStyle.fill;
}

/// Moves anchors and prices by one screen offset, rigid on screen (also on a
/// log scale and across gaps).
class Mover {
  Mover(this.c, this.delta);

  final DrawingCoords c;
  final Offset delta;

  Anchor anchor(Anchor a) {
    final i = c.index(a.t) + delta.dx / c.frame.viewport.barWidth;
    return Anchor(c.timeAt(i).round(), price(a.p));
  }

  int price(int p) => c.p(c.y(p) + delta.dy);
}

/// A tool's screen geometry of one drawing for one frame.
abstract class ToolGeom {
  /// Paints on a canvas clipped to the price plot.
  void paint(Canvas canvas, DrawLook look);

  /// Whether [p] is on the body, within [tol] px. Handles are tested apart.
  bool hitTest(Offset p, double tol);

  /// Points the user can drag, in the order `moveHandle` takes.
  List<Offset> get handles;

  /// Points shown while selected that are not handles.
  List<Offset> get markers => const [];
}

/// How a text tool's editor works.
@immutable
class TextSpec {
  const TextSpec({
    required this.get,
    required this.set,
    required this.max,
    required this.count,
    required this.limit,
  });

  final String Function(DrawingBody body) get;
  final DrawingBody Function(DrawingBody body, String text) set;

  /// The engine's limit, in what [count] counts.
  final int max;
  final int Function(String text) count;

  /// The text cut to what the engine takes.
  final String Function(String text) limit;
}

/// One drawing tool. The chart knows tools only through this contract: a new
/// tool is one class listed in `drawingTools` (plus its body in the model and
/// the engine). Ported from upstream `drawings/registry.ts` `ToolDef`.
abstract class DrawingTool<B extends DrawingBody> {
  const DrawingTool();

  ToolId get id;
  String get kind;
  ToolGroup get group;

  /// Points placed one per tap (or press, drag and release).
  int get clicks;

  /// Points follow the finger; the drawing is made on release.
  bool get stroke => false;

  /// Stays picked after a placement.
  bool get sticky => false;

  /// The body from the placed points; also called with the finger as the last
  /// point, for the preview.
  B create(List<Anchor> points, DrawingCoords c);

  ToolGeom layout(B body, DrawingCoords c, PositionOutcome? outcome);

  B moveBy(B body, Mover m);

  /// Handle [index] dragged to [a]; returns [body] itself when the result
  /// would be invalid.
  B moveHandle(B body, int index, Anchor a);

  /// A handle that moves the whole drawing, as a drag of its body does.
  int? get grip => null;

  /// Style controls: a text label has no width or dash.
  bool get hasWidth => true;
  bool get hasDash => true;

  /// Prices tagged on the price axis.
  List<int> axisPrices(B body) => const [];

  /// Set for tools that hold text written in an editor.
  TextSpec? get text => null;
}

// ---- Painting helpers -----------------------------------------------------

/// Fill opacity of a zone (rectangle, channel band), relative to its line.
const double zoneFillOpacity = 0.15;

/// Dash pattern on [path] when [dash], as a new path.
Path dashed(Path path, bool dash, double width) {
  if (!dash) return path;
  final on = 4 + 2 * width;
  final off = 3 + 2 * width;
  final out = Path();
  for (final m in path.computeMetrics()) {
    var d = 0.0;
    while (d < m.length) {
      out.addPath(m.extractPath(d, d + on), Offset.zero);
      d += on + off;
    }
  }
  return out;
}

/// Strokes [path] with the look (dashes and width).
void strokePath(Canvas canvas, Path path, DrawLook look) =>
    canvas.drawPath(dashed(path, look.dash, look.width), look.stroke);

/// Text laid out once for painting.
TextPainter layoutText(
  String text,
  TextStyle style,
  TextScaler scaler, {
  double? maxWidth,
}) => TextPainter(
  text: TextSpan(text: text, style: style),
  textDirection: TextDirection.ltr,
  textScaler: scaler,
)..layout(maxWidth: maxWidth ?? double.infinity);

/// An opaque pill in the chart ground behind text, so it stays readable over
/// candles and grid.
void pill(Canvas canvas, Rect r, Color background) {
  final radius = ui.Radius.circular(
    [r.height / 2, r.width / 2, 4.0].reduce((a, b) => a < b ? a : b),
  );
  canvas.drawRRect(
    RRect.fromRectAndRadius(r, radius),
    Paint()..color = background,
  );
}
