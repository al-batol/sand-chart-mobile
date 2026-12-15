import 'package:flutter_test/flutter_test.dart';
import 'package:sandchart_chart/sandchart_chart.dart';

import 'coords_helper.dart';

// Bar i at x = 10 i + 10, price p at y = (1000 - p) * 0.4.
Offset px(int bar, int p) => Offset(10.0 * bar + 10, (1000 - p) * 0.4);
Anchor at(int bar, int p) => Anchor(bar * hour, p);

void main() {
  final c = testCoords();
  late DrawingController d;
  late List<List<DrawingChange>> steps;
  var n = 0;

  setUp(() {
    n = 0;
    d = DrawingController(newId: () => 'id${n++}');
    steps = [];
    d.onCommit = steps.add;
  });

  void tap(Offset p, [int pointer = 1]) {
    d
      ..pointerDown(pointer, p, c)
      ..pointerUp(pointer, p, c);
  }

  void drag(Offset from, Offset to, [int pointer = 1]) {
    d
      ..pointerDown(pointer, from, c)
      ..pointerMove(pointer, Offset.lerp(from, to, 0.5)!, c)
      ..pointerMove(pointer, to, c)
      ..pointerUp(pointer, to, c);
  }

  group('placing', () {
    test('a two-point tool by two taps, then the tool is put down', () {
      d.selectTool(ToolId.trend);
      expect(d.claims(px(10, 500), c), isTrue);
      tap(px(10, 500));
      expect(steps, isEmpty);
      expect(d.previewDrawing(c), isNotNull);
      tap(px(20, 750));
      expect(steps, hasLength(1));
      final added = steps.single.single.after!;
      expect(added.body, TrendBody(a: at(10, 500), b: at(20, 750)));
      expect(added.id, 'id0');
      expect(d.tool, isNull);
      expect(d.selectedId, 'id0');
      expect(d.drawings, [added]);
    });

    test('a two-point tool by press, drag and release', () {
      d.selectTool(ToolId.rect);
      drag(px(10, 600), px(20, 400));
      expect(
        steps.single.single.after!.body,
        RectBody(a: at(10, 600), b: at(20, 400)),
      );
    });

    test('a tap on the same spot twice waits for a different point', () {
      d
        ..selectTool(ToolId.arrow)
        ..pointerDown(1, px(10, 500), c)
        ..pointerUp(1, px(10, 500), c);
      tap(px(10, 500));
      expect(steps, isEmpty);
      tap(px(12, 500));
      expect(steps, hasLength(1));
    });

    test('a channel takes three taps', () {
      d.selectTool(ToolId.channel);
      tap(px(10, 500));
      tap(px(20, 600));
      expect(steps, isEmpty);
      tap(px(15, 650));
      final body = steps.single.single.after!.body as ChannelBody;
      expect(body.c, at(15, 650));
    });

    test('a one-point tool lands where the finger lifts', () {
      d.selectTool(ToolId.hline);
      drag(px(10, 500), px(10, 600));
      expect(steps.single.single.after!.body, const HlineBody(600));
    });

    test('the brush follows the finger and stays picked', () {
      d
        ..selectTool(ToolId.brush)
        ..pointerDown(1, px(10, 500), c);
      for (var i = 1; i <= 10; i++) {
        d.pointerMove(1, px(10 + i, 500 + 20 * (i % 2)), c);
      }
      d.pointerUp(1, px(20, 500), c);
      final body = steps.single.single.after!.body as BrushBody;
      expect(body.points.length, greaterThan(2));
      expect(d.tool, ToolId.brush);
      expect(d.selectedId, isNull);
    });

    test('a text tool asks for its text and stores nothing empty', () {
      ChartDrawing? draft;
      d
        ..onTextNeeded = ((x) => draft = x)
        ..selectTool(ToolId.text);
      tap(px(10, 500));
      expect(draft, isNotNull);
      expect(steps, isEmpty);
      d.commitText(draft!, '   ');
      expect(steps, isEmpty);
      d.commitText(draft!, 'Hello');
      expect((steps.single.single.after!.body as TextBody).text, 'Hello');
    });

    test('new drawings stack on top and take the last style', () {
      d
        ..style = const DrawingStyle(color: 3, width: 1)
        ..selectTool(ToolId.hline);
      tap(px(10, 500));
      d.selectTool(ToolId.hline);
      tap(px(10, 600));
      expect(d.drawings.map((x) => x.z), [0, 1]);
      expect(d.drawings.last.style, const DrawingStyle(color: 3, width: 1));
    });

    test('the magnet snaps to the bar price', () {
      d
        ..magnet = true
        ..selectTool(ToolId.hline);
      // Bar 10's high is 610; the finger is 5 ticks (2 px) off.
      tap(px(10, 605));
      expect(steps.single.single.after!.body, const HlineBody(610));
    });
  });

  group('editing', () {
    setUp(() {
      d.setDrawings([
        ChartDrawing(
          id: 'a',
          body: TrendBody(a: at(10, 500), b: at(20, 750)),
        ),
        const ChartDrawing(id: 'h', body: HlineBody(300), z: 1),
      ]);
    });

    test('a tap selects the top drawing under it and deselects elsewhere', () {
      d.tap(px(15, 625), c);
      expect(d.selectedId, 'a');
      d.tap(px(40, 300), c);
      expect(d.selectedId, 'h');
      d.tap(px(40, 900), c);
      expect(d.selectedId, isNull);
    });

    test('only the selected unlocked drawing claims the finger', () {
      expect(d.claims(px(15, 625), c), isFalse);
      d.select('a');
      expect(d.claims(px(15, 625), c), isTrue);
      expect(d.claims(px(40, 900), c), isFalse);
      d.setDrawings([
        for (final x in d.drawings)
          if (x.id == 'a') x.copyWith(locked: true) else x,
      ]);
      expect(d.claims(px(15, 625), c), isFalse);
    });

    test('dragging a handle reshapes as one step on release', () {
      d
        ..select('a')
        ..pointerDown(1, px(20, 750), c)
        ..pointerMove(1, px(25, 800), c);
      expect(steps, isEmpty);
      expect((d.dragging!.body as TrendBody).b, at(25, 800));
      d.pointerUp(1, px(25, 800), c);
      final change = steps.single.single;
      expect((change.before!.body as TrendBody).b, at(20, 750));
      expect((change.after!.body as TrendBody).b, at(25, 800));
      expect(d.dragging, isNull);
    });

    test('dragging the body or the grip moves it rigidly', () {
      d.select('a');
      drag(px(12, 550), px(14, 650));
      final body = steps.single.single.after!.body as TrendBody;
      expect(body.a, at(12, 600));
      expect(body.b, at(22, 850));
    });

    test('a tap on the selected drawing changes nothing', () {
      d.select('a');
      tap(px(12, 550));
      expect(steps, isEmpty);
    });

    test('a cancelled drag stores nothing', () {
      d
        ..select('a')
        ..pointerDown(1, px(12, 550), c)
        ..pointerMove(1, px(30, 900), c)
        ..pointerCancel(1);
      expect(steps, isEmpty);
      expect(d.dragging, isNull);
    });

    test('update, delete, hide and show are steps', () {
      d.update('a', (x) => x.copyWith(style: const DrawingStyle(color: 5)));
      expect(steps.last.single.after!.style.color, 5);
      expect(d.style.color, 5);
      d
        ..select('h')
        ..deleteSelected();
      expect(steps.last.single.after, isNull);
      expect(d.byId('h'), isNull);
      d.update('a', (x) => x.copyWith(hidden: true));
      expect(d.hiddenCount, 1);
      expect(d.visible(), isEmpty);
      d.showHidden();
      expect(d.hiddenCount, 0);
      expect(steps, hasLength(4));
    });

    test('apply takes a step back without reporting it', () {
      d
        ..select('h')
        ..deleteSelected()
        ..apply([for (final ch in steps.last) ch.inverse]);
      expect(d.byId('h'), isNotNull);
      expect(steps, hasLength(1));
    });

    test('picking a tool deselects and shows hidden-all drawings', () {
      d
        ..select('a')
        ..hideAll = true;
      expect(d.selectedId, isNull);
      expect(d.visible(), isEmpty);
      d.selectTool(ToolId.trend);
      expect(d.hideAll, isFalse);
    });

    test('editing a note to empty deletes it', () {
      d.setDrawings(
        [const NoteBody(t: 10 * hour, text: 'x')]
            .map((b) => ChartDrawing(id: 'n', body: b))
            .toList(),
      );
      d.editText('n', 'new'); // ignore: cascade_invocations, reads as two steps
      final note = d.byId('n')!.body as NoteBody;
      expect(note.text, 'new');
      d.editText('n', '');
      expect(d.byId('n'), isNull);
    });
  });
}
