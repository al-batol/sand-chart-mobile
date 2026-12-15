import 'dart:ui';

import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sandchart_chart/sandchart_chart.dart';

import 'coords_helper.dart';

const theme = DrawingTheme(
  palette: [
    Color(0xFF6E9FD8),
    Color(0xFFD7A85A),
    Color(0xFF4FB0A0),
    Color(0xFFA58BD6),
    Color(0xFFD9829B),
    Color(0xFF94B85E),
    Color(0xFFE08A5C),
    Color(0xFF8FA3B8),
  ],
  background: Color(0xFF000000),
  foreground: Color(0xFFFFFFFF),
  up: Color(0xFF00FF00),
  down: Color(0xFFFF0000),
  positionProfit: Color(0x22FFFFFF),
  positionRisk: Color(0x44FFFFFF),
  labelStyle: TextStyle(fontSize: 11),
  handleSize: 12,
);

const look = DrawLook(
  color: Color(0xFF6E9FD8),
  width: 2,
  dash: true,
  theme: theme,
  textScaler: TextScaler.noScaling,
);

/// Paints [g] into a picture: it must not throw.
void paints(ToolGeom g) {
  final rec = PictureRecorder();
  g.paint(Canvas(rec), look);
  rec.endRecording().dispose();
}

// Bar i at x = 10 i + 10, price p at y = (1000 - p) * 0.4.
Anchor at(int bar, int p) => Anchor(bar * hour, p);
Offset px(int bar, int p) => Offset(10.0 * bar + 10, (1000 - p) * 0.4);

void main() {
  final c = testCoords();

  test('the registry has 15 tools with unique ids, every kind painted', () {
    expect(drawingTools, hasLength(15));
    expect(drawingTools.map((t) => t.id).toSet(), hasLength(15));
    expect(drawingTools.map((t) => t.kind).toSet(), hasLength(12));
    for (final g in ToolGroup.values) {
      expect(toolsOf(g), isNotEmpty, reason: '$g');
    }
  });

  test('toolIdOf names a stored drawing by its body', () {
    expect(toolIdOf(TrendBody(a: at(1, 1), b: at(2, 2))), ToolId.trend);
    expect(
      toolIdOf(TrendBody(a: at(1, 1), b: at(2, 2), extendRight: true)),
      ToolId.ray,
    );
    expect(
      toolIdOf(
        TrendBody(
          a: at(1, 1),
          b: at(2, 2),
          extendLeft: true,
          extendRight: true,
        ),
      ),
      ToolId.extended,
    );
    expect(
      toolIdOf(defaultPosition(PositionSide.short, at(1, 500), c.step)),
      ToolId.short,
    );
  });

  group('trend line', () {
    final tool = toolById(ToolId.trend) as DrawingTool<TrendBody>;
    final body = tool.create([at(10, 500), at(20, 750)], c);

    test('creates, lays out and hit-tests', () {
      expect(body, TrendBody(a: at(10, 500), b: at(20, 750)));
      final g = tool.layout(body, c, null);
      expect(g.hitTest(const Offset(160, 152), 4), isTrue);
      expect(g.hitTest(const Offset(160, 180), 4), isFalse);
      expect(g.handles, [px(10, 500), px(20, 750), const Offset(160, 150)]);
      paints(g);
    });

    test('a log chart makes a log line', () {
      final log = testCoords(mode: PriceScaleMode.log, min: 1);
      expect(tool.create([at(1, 10), at(2, 20)], log).log, isTrue);
    });

    test('ray and extended set their flags by direction', () {
      final ray = toolById(ToolId.ray) as DrawingTool<TrendBody>;
      expect(ray.create([at(10, 1), at(20, 2)], c).extendRight, isTrue);
      final left = ray.create([at(20, 1), at(10, 2)], c);
      expect((left.extendLeft, left.extendRight), (true, false));
      final ext = toolById(ToolId.extended) as DrawingTool<TrendBody>;
      final e = ext.create([at(10, 1), at(20, 2)], c);
      expect((e.extendLeft, e.extendRight), (true, true));
    });

    test('handles move an end; meeting ends are refused; moveBy is rigid', () {
      expect(tool.moveHandle(body, 1, at(30, 600)).b, at(30, 600));
      expect(tool.moveHandle(body, 0, body.b), same(body));
      final moved = tool.moveBy(body, Mover(c, const Offset(20, -40)));
      expect(moved.a, at(12, 600));
      expect(moved.b, at(22, 850));
    });
  });

  test('horizontal line and ray tag their price and move by price', () {
    final h = toolById(ToolId.hline) as DrawingTool<HlineBody>;
    final body = h.create([at(10, 500)], c);
    expect(body, const HlineBody(500));
    final g = h.layout(body, c, null);
    expect(g.hitTest(const Offset(700, 202), 4), isTrue);
    expect(g.handles.single.dy, 200);
    paints(g);
    expect(h.axisPrices(body), [500]);
    expect(
      h.moveBy(body, Mover(c, const Offset(50, -40))),
      const HlineBody(600),
    );

    final r = toolById(ToolId.hray) as DrawingTool<HrayBody>;
    final ray = r.create([at(10, 500)], c);
    final rg = r.layout(ray, c, null);
    expect(rg.hitTest(const Offset(700, 200), 4), isTrue);
    expect(rg.hitTest(const Offset(50, 200), 4), isFalse);
    expect(rg.handles, [px(10, 500)]);
    paints(rg);
  });

  test('vertical line snaps to the bar open under the tap', () {
    final v = toolById(ToolId.vline) as DrawingTool<VlineBody>;
    final body = v.create([const Anchor(10 * hour + hour ~/ 3, 1)], c);
    expect(body, const VlineBody(10 * hour));
    final g = v.layout(body, c, null);
    expect(g.hitTest(const Offset(111, 50), 4), isTrue);
    expect(g.handles, [const Offset(110, 200)]);
    paints(g);
  });

  group('channel', () {
    final tool = toolById(ToolId.channel) as DrawingTool<ChannelBody>;
    final body = tool.create([at(10, 500), at(20, 600), at(15, 650)], c);

    test('places the parallel through the third point', () {
      final g = tool.layout(body, c, null);
      // Base 500→600; c at bar 15 is 100 above the base: parallel 600→700.
      expect(g.handles.sublist(0, 4), [
        px(10, 500),
        px(20, 600),
        px(10, 600),
        px(20, 700),
      ]);
      expect(g.hitTest(const Offset(160, (1000 - 600) * 0.4), 1), isTrue);
      expect(g.hitTest(const Offset(400, 10), 4), isFalse);
      paints(g);
    });

    test('a base end keeps the offset; a parallel handle changes it', () {
      final moved = tool.moveHandle(body, 1, at(20, 700));
      expect(moved.b, at(20, 700));
      // At bar 15 the base is now 600: the parallel stays 100 above.
      expect(moved.c, at(15, 700));
      final wider = tool.moveHandle(body, 2, at(10, 700));
      expect(wider.c, at(10, 700));
    });

    test('while placing, the parallel lies on the base', () {
      final g = tool.layout(
        tool.create([at(10, 500), at(20, 600)], c),
        c,
        null,
      );
      expect(g.handles[2], g.handles[0]);
      paints(g);
    });
  });

  group('rectangle', () {
    final tool = toolById(ToolId.rect) as DrawingTool<RectBody>;
    final body = tool.create([at(10, 600), at(20, 400)], c);

    test('hit inside, eight handles, sides move alone', () {
      final g = tool.layout(body, c, null);
      expect(g.hitTest(px(15, 500), 0), isTrue);
      expect(g.hitTest(px(30, 500), 4), isFalse);
      expect(g.handles, hasLength(8));
      paints(g);
      // The top edge (a's price) to 700: b untouched.
      expect(
        tool.moveHandle(body, 4, at(14, 700)),
        RectBody(a: at(10, 700), b: at(20, 400)),
      );
      expect(tool.moveHandle(body, 2, body.a), same(body));
    });

    test('extend right runs to the plot edge', () {
      final g = tool.layout(
        RectBody(a: at(10, 600), b: at(20, 400), extendRight: true),
        c,
        null,
      );
      expect(g.hitTest(px(70, 500), 0), isTrue);
    });
  });

  test('Fibonacci levels: 0 at the end, 1 at the start, labelled', () {
    final tool = toolById(ToolId.fib) as DrawingTool<FibBody>;
    final body = tool.create([at(10, 100), at(20, 900)], c);
    expect(body.levels, fibLevels);
    expect(fibPrice(body, 0), 900);
    expect(fibPrice(body, 1), 100);
    expect(fibPrice(body, 0.5), 500);
    expect(fibLevelLabel(1), '1');
    expect(fibLevelLabel(0.618), '0.618');
    final g = tool.layout(body, c, null);
    expect(g.hitTest(px(15, 500), 2), isTrue);
    expect(g.hitTest(px(15, 520), 2), isFalse);
    paints(g);
  });

  group('positions', () {
    final long = toolById(ToolId.long) as DrawingTool<PositionBody>;
    final short = toolById(ToolId.short) as DrawingTool<PositionBody>;

    test('defaults: 1.5 % stop, 3 R take, 20 bars', () {
      final b = long.create([at(10, 10000)], c);
      expect((b.stop, b.take, b.endT), (9850, 10450, 30 * hour));
      expect(b.isValid, isTrue);
      final s = short.create([at(10, 10000)], c);
      expect((s.stop, s.take), (10150, 9550));
      expect(positionStats(b), (take: '+4.50%', stop: '−1.50%', rr: '3.0'));
    });

    test('handles keep the rules', () {
      final b = long.create([at(10, 500)], c);
      // A stop dragged above the entry stays one tick under it.
      expect(long.moveHandle(b, 0, at(10, 900)).stop, 499);
      expect(long.moveHandle(b, 1, at(10, 700)).take, 700);
      expect(long.moveHandle(b, 3, at(5, 500)).endT, 10 * hour + 1);
      final entry = long.moveHandle(b, 2, at(10, 1000));
      expect(entry.entry.p, b.take - 1);
    });

    test('paints with and without an outcome', () {
      final b = long.create([at(10, 500)], c);
      paints(long.layout(b, c, null));
      paints(
        long.layout(
          b,
          c,
          const PositionOutcome(
            status: PositionStatus.stop,
            exitTime: 12 * hour,
            ambiguous: true,
            r: -1,
          ),
        ),
      );
      paints(
        long.layout(b, c, const PositionOutcome(status: PositionStatus.open)),
      );
      final g = long.layout(b, c, null);
      expect(g.handles, hasLength(4));
      expect(g.hitTest(px(15, 495), 0), isTrue);
    });
  });

  test('brush simplifies the stroke and only moves', () {
    final tool = toolById(ToolId.brush) as DrawingTool<BrushBody>;
    expect(tool.stroke && tool.sticky, isTrue);
    final pts = [for (var i = 0; i < 30; i++) at(10 + i, 500)];
    final body = tool.create(pts, c);
    expect(body.points, [pts.first, pts.last]);
    final g = tool.layout(body, c, null);
    expect(g.handles, isEmpty);
    expect(g.markers, hasLength(2));
    expect(g.hitTest(px(20, 500), 2), isTrue);
    paints(g);
    expect(tool.create([at(1, 1)], c).points, hasLength(2));
  });

  test('text label: editor limits, no width or dash, hit after paint', () {
    final tool = toolById(ToolId.text) as DrawingTool<TextBody>;
    expect(tool.hasWidth || tool.hasDash, isFalse);
    final spec = tool.text!;
    final body = spec.set(tool.create([at(10, 500)], c), 'Hello') as TextBody;
    expect(spec.get(body), 'Hello');
    expect(clampLabelText('a\r\nb\u0007'), 'a\nb ');
    expect(
      clampLabelText(List.filled(12, 'x').join('\n')).split('\n'),
      hasLength(8),
    );
    expect(clampLabelText('é' * 600).runes.length, textMaxChars);
    final g = tool.layout(body, c, null);
    paints(g);
    expect(g.hitTest(px(10, 500) + const Offset(5, 5), 0), isTrue);
  });

  test('note sits above the bar high and counts UTF-8 bytes', () {
    final tool = toolById(ToolId.note) as DrawingTool<NoteBody>;
    final body = tool.create([const Anchor(10 * hour + 5, 1)], c);
    expect(body.t, 10 * hour);
    final g = tool.layout(body, c, null);
    // Bar 10's high is 610: y = 156, the dot 12 px above it.
    expect(g.hitTest(const Offset(110, 144), 2), isTrue);
    paints(g);
    expect(noteBytes('é'), 2);
    expect(clampNoteText('é' * 3, 5), 'éé');
  });

  test('arrow: head hit and grip in the middle', () {
    final tool = toolById(ToolId.arrow) as DrawingTool<ArrowBody>;
    final body = tool.create([at(10, 500), at(20, 500)], c);
    final g = tool.layout(body, c, null);
    paints(g);
    expect(g.hitTest(px(15, 500), 1), isTrue);
    expect(g.handles.last, px(15, 500));
    expect(tool.grip, 2);
  });
}
