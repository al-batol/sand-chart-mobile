import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

import 'package:sandchart_chart/src/drawings/coords.dart';
import 'package:sandchart_chart/src/drawings/geometry.dart';
import 'package:sandchart_chart/src/drawings/model.dart';
import 'package:sandchart_chart/src/drawings/registry.dart';
import 'package:sandchart_chart/src/drawings/tool_def.dart';

/// One stored change: a new drawing (`before` null), an edit, or a delete
/// (`after` null).
@immutable
class DrawingChange {
  const DrawingChange({this.before, this.after})
    : assert(before != null || after != null, 'a change changes something');

  final ChartDrawing? before;
  final ChartDrawing? after;

  /// The change that takes this one back.
  DrawingChange get inverse => DrawingChange(before: after, after: before);

  String get id => (after ?? before)!.id;

  @override
  bool operator ==(Object other) =>
      other is DrawingChange && other.before == before && other.after == after;

  @override
  int get hashCode => Object.hash(before, after);

  @override
  String toString() => 'DrawingChange($before -> $after)';
}

/// The part of a drawing under a finger: its body (null) or a handle index.
typedef DrawingHit = ({String id, int? handle});

/// Touch distances in logical px.
abstract final class DrawingTouch {
  /// A finger this close to a line is on it.
  static const double bodyTolerance = 12;

  /// A finger this close to a handle grabs it (half a 48 dp touch target).
  static const double handleRadius = 24;

  /// A finger that moves less than this is a tap.
  static const double slop = 8;
}

/// Frame-rate state of the drawings on one chart: the list on screen, the
/// selection, the active tool and its placed points, a drag in progress and
/// the magnet. Pure logic and no widgets: `DrawingLayer` feeds it pointer
/// events. Every stored change goes to [onCommit] as one step; the app saves
/// it and keeps the undo history.
///
/// Ported from upstream `drawings/state.ts` and the pointer half of
/// `layer.ts`, for touch: a tool places points by taps or by press, drag and
/// release; only the selected drawing takes drags, so panning stays free.
class DrawingController extends ChangeNotifier {
  DrawingController({String Function()? newId}) : _newId = newId ?? _randomId;

  static final math.Random _rng = math.Random();

  static String _randomId() {
    final t = DateTime.now().microsecondsSinceEpoch.toRadixString(36);
    final r = _rng.nextInt(1 << 32).toRadixString(36);
    return 'd$t$r';
  }

  final String Function() _newId;

  /// A step of changes to store, all or none.
  ValueChanged<List<DrawingChange>>? onCommit;

  /// A new drawing of a text tool waits for its text; call [commitText].
  ValueChanged<ChartDrawing>? onTextNeeded;

  List<ChartDrawing> _drawings = const [];
  Map<String, PositionOutcome> _outcomes = const {};
  String? _selected;
  ToolId? _tool;
  final List<Anchor> _points = [];
  final List<Anchor> _stroke = [];
  Anchor? _preview;
  bool _magnet = false;
  bool _hideAll = false;
  DrawingStyle _style = const DrawingStyle();

  // A pointer in progress.
  int? _pointer;
  Offset _downAt = Offset.zero;
  bool _moved = false;
  bool _addedOnDown = false;
  Anchor? _downAnchor;
  _Drag? _drag;

  // Geometry cache for one frame.
  Object? _cacheKey;
  final Map<String, ToolGeom> _geoms = {};

  // ---- State --------------------------------------------------------------

  /// Paint order: z ascending, then id.
  List<ChartDrawing> get drawings => _drawings;
  Map<String, PositionOutcome> get outcomes => _outcomes;

  ChartDrawing? byId(String id) {
    for (final d in _drawings) {
      if (d.id == id) return d;
    }
    return null;
  }

  /// The selected drawing's id; never a hidden one.
  String? get selectedId => _selected;
  ChartDrawing? get selected => _selected == null ? null : byId(_selected!);

  ToolId? get tool => _tool;
  bool get magnet => _magnet;
  bool get hideAll => _hideAll;

  /// The style of the next new drawing (the last one picked).
  DrawingStyle get style => _style;
  set style(DrawingStyle s) {
    if (s == _style) return;
    _style = s;
    notifyListeners();
  }

  /// How many drawings are hidden one by one.
  int get hiddenCount => _drawings.where((d) => d.hidden).length;

  /// A drawing being dragged, as it looks now (not stored yet).
  ChartDrawing? get dragging => _drag?.current;

  /// Placed points plus the finger, for painting the drawing being placed.
  ChartDrawing? previewDrawing(DrawingCoords c) {
    final t = _tool;
    if (t == null) return null;
    final tool = toolById(t);
    final List<Anchor> pts;
    if (tool.stroke) {
      if (_stroke.isEmpty) return null;
      pts = _stroke;
    } else {
      final p = _preview;
      if (_points.isEmpty) return null;
      pts = [..._points, ?p];
    }
    if (pts.isEmpty || c.count == 0) return null;
    return ChartDrawing(
      id: '_preview',
      body: tool.create(pts, c),
      style: _style,
    );
  }

  /// Replaces the list (loaded or saved by the engine). Keeps the selection
  /// when the drawing is still there and visible.
  void setDrawings(List<ChartDrawing> list) {
    _drawings = [...list]..sort(_byZ);
    final s = selected;
    if (s == null || s.hidden) _selected = null;
    _invalidate();
    notifyListeners();
  }

  void setOutcomes(Map<String, PositionOutcome> outcomes) {
    if (mapEquals(outcomes, _outcomes)) return;
    _outcomes = Map.unmodifiable(outcomes);
    _invalidate();
    notifyListeners();
  }

  static int _byZ(ChartDrawing a, ChartDrawing b) {
    final z = a.z.compareTo(b.z);
    return z != 0 ? z : a.id.compareTo(b.id);
  }

  /// Picks a tool (null puts it down). Picking one deselects and shows
  /// drawings hidden with "hide all", so nothing is placed unseen.
  void selectTool(ToolId? id) {
    _points.clear();
    _stroke.clear();
    _preview = null;
    if (id != null) {
      _selected = null;
      _hideAll = false;
    }
    _tool = id;
    notifyListeners();
  }

  /// Selects [id] (null deselects).
  void select(String? id) {
    final d = id == null ? null : byId(id);
    final next = d == null || d.hidden ? null : d.id;
    if (next == _selected) return;
    _selected = next;
    notifyListeners();
  }

  set magnet(bool on) {
    if (on == _magnet) return;
    _magnet = on;
    notifyListeners();
  }

  set hideAll(bool on) {
    if (on == _hideAll) return;
    _hideAll = on;
    if (on) _selected = null;
    notifyListeners();
  }

  // ---- Edits ----------------------------------------------------------------

  void _commit(List<DrawingChange> step) {
    if (step.isEmpty) return;
    final byId = {for (final d in _drawings) d.id: d};
    for (final c in step) {
      final after = c.after;
      if (after == null) {
        byId.remove(c.id);
      } else {
        byId[after.id] = after;
      }
    }
    setDrawings(byId.values.toList());
    onCommit?.call(step);
  }

  /// Applies a step that came from elsewhere (undo or redo) to the list
  /// without reporting it.
  void apply(List<DrawingChange> step) {
    final byId = {for (final d in _drawings) d.id: d};
    for (final c in step) {
      final after = c.after;
      if (after == null) {
        byId.remove(c.id);
      } else {
        byId[after.id] = after;
      }
    }
    setDrawings(byId.values.toList());
  }

  /// Changes one drawing (style, lock, hide, tool options, text) as one step.
  void update(String id, ChartDrawing Function(ChartDrawing d) change) {
    final before = byId(id);
    if (before == null) return;
    final after = change(before);
    if (after == before) return;
    if (after.style != before.style) _style = after.style;
    _commit([DrawingChange(before: before, after: after)]);
  }

  /// Deletes the selected drawing.
  void deleteSelected() {
    final d = selected;
    if (d == null) return;
    _selected = null;
    _commit([DrawingChange(before: d)]);
  }

  /// Shows every drawing hidden one by one, as one step.
  void showHidden() {
    _commit([
      for (final d in _drawings)
        if (d.hidden)
          DrawingChange(before: d, after: d.copyWith(hidden: false)),
    ]);
  }

  /// Stores a text tool's new drawing with [text]; an empty text stores
  /// nothing.
  void commitText(ChartDrawing draft, String text) {
    final spec = toolFor(draft.body).text;
    if (spec == null) return;
    final clean = spec.limit(text);
    if (clean.trim().isEmpty) return;
    final d = draft.copyWith(body: spec.set(draft.body, clean));
    _selected = d.id;
    _commit([DrawingChange(after: d)]);
  }

  /// Changes the text of a stored note or label; an empty text deletes it.
  void editText(String id, String text) {
    final d = byId(id);
    if (d == null) return;
    final spec = toolFor(d.body).text;
    if (spec == null) return;
    final clean = spec.limit(text);
    if (clean.trim().isEmpty) {
      if (_selected == id) _selected = null;
      _commit([DrawingChange(before: d)]);
      return;
    }
    update(id, (d) => d.copyWith(body: spec.set(d.body, clean)));
  }

  int get _topZ => _drawings.isEmpty ? 0 : _drawings.last.z + 1;

  void _place(DrawingCoords c, List<Anchor> pts) {
    final tool = toolById(_tool!);
    final body = tool.create(pts, c);
    final d = ChartDrawing(id: _newId(), body: body, style: _style, z: _topZ);
    _points.clear();
    _stroke.clear();
    _preview = null;
    if (!tool.sticky) _tool = null;
    if (tool.text != null) {
      notifyListeners();
      onTextNeeded?.call(d);
      return;
    }
    _selected = tool.sticky ? null : d.id;
    _commit([DrawingChange(after: d)]);
  }

  // ---- Geometry and hit tests -------------------------------------------------

  void _invalidate() {
    _cacheKey = null;
    _geoms.clear();
  }

  /// The geometry of [d] for the frame of [c], cached until the frame or the
  /// list changes.
  ToolGeom geometry(ChartDrawing d, DrawingCoords c) {
    final key = (
      c.frame,
      c.count,
      c.times.isEmpty ? null : c.times[c.count - 1],
    );
    if (key != _cacheKey) {
      _geoms.clear();
      _cacheKey = key;
    }
    if (identical(d, _drag?.current)) {
      return toolFor(d.body).layout(d.body, c, null);
    }
    return _geoms.putIfAbsent(
      d.id,
      () => toolFor(d.body).layout(d.body, c, _outcomes[d.id]),
    );
  }

  /// Drawings painted now, in paint order (a dragged one as it looks now).
  Iterable<ChartDrawing> visible() sync* {
    if (_hideAll) return;
    final drag = _drag?.current;
    for (final d in _drawings) {
      if (d.hidden) continue;
      yield drag != null && drag.id == d.id ? drag : d;
    }
  }

  /// The top-most drawing under [p]: a handle of the selected one first.
  DrawingHit? hitTest(Offset p, DrawingCoords c) {
    if (c.count == 0 || !c.frame.priceRect.contains(p)) return null;
    final s = selected;
    if (s != null && !s.hidden && !_hideAll) {
      final g = geometry(s, c);
      final hs = g.handles;
      var best = -1;
      var bestD = DrawingTouch.handleRadius;
      for (var i = 0; i < hs.length; i++) {
        final d = (hs[i] - p).distance;
        if (d <= bestD) {
          bestD = d;
          best = i;
        }
      }
      if (best >= 0) return (id: s.id, handle: best);
      if (g.hitTest(p, DrawingTouch.bodyTolerance)) {
        return (id: s.id, handle: null);
      }
    }
    final list = visible().toList();
    for (final d in list.reversed) {
      if (geometry(d, c).hitTest(p, DrawingTouch.bodyTolerance)) {
        return (id: d.id, handle: null);
      }
    }
    return null;
  }

  /// Whether a finger down at [p] belongs to the drawings rather than to the
  /// chart's pan and zoom: a tool is picked, or it lands on the selected,
  /// unlocked drawing.
  bool claims(Offset p, DrawingCoords c) {
    if (!c.frame.priceRect.contains(p) || c.count == 0) return false;
    if (_tool != null) return true;
    final s = selected;
    if (s == null || s.locked) return false;
    final hit = hitTest(p, c);
    return hit != null && hit.id == s.id;
  }

  Anchor _anchor(Offset p, DrawingCoords c) {
    if (_magnet) {
      final snapped = snapToBar(c, p);
      if (snapped != null) return snapped;
    }
    return c.anchorAt(p.dx, p.dy);
  }

  // ---- Pointer events (from DrawingLayer, for claimed pointers) -------------

  void pointerDown(int pointer, Offset p, DrawingCoords c) {
    if (_pointer != null) return;
    _pointer = pointer;
    _downAt = p;
    _moved = false;
    _addedOnDown = false;
    final t = _tool;
    if (t != null) {
      final a = _anchor(p, c);
      _downAnchor = a;
      _preview = a;
      if (toolById(t).stroke) {
        _stroke
          ..clear()
          ..add(a);
      } else if (_points.isEmpty) {
        _points.add(a);
        _addedOnDown = true;
      }
      notifyListeners();
      return;
    }
    final hit = hitTest(p, c);
    final s = selected;
    if (hit != null && s != null && hit.id == s.id && !s.locked) {
      _drag = _Drag(original: s, handle: hit.handle, current: s);
    }
  }

  void pointerMove(int pointer, Offset p, DrawingCoords c) {
    if (pointer != _pointer) return;
    if (!_moved && (p - _downAt).distance > DrawingTouch.slop) _moved = true;
    final t = _tool;
    if (t != null) {
      final a = _anchor(p, c);
      _preview = a;
      if (toolById(t).stroke && _moved && _stroke.last != a) _stroke.add(a);
      notifyListeners();
      return;
    }
    final drag = _drag;
    if (drag == null || !_moved) return;
    final tool = toolFor(drag.original.body);
    final grip = drag.handle != null && drag.handle == tool.grip;
    final body = drag.handle == null || grip
        ? tool.moveBy(drag.original.body, Mover(c, p - _downAt))
        : tool.moveHandle(drag.original.body, drag.handle!, _anchor(p, c));
    drag.current = drag.original.copyWith(body: body);
    _geoms.remove(drag.original.id);
    notifyListeners();
  }

  void pointerUp(int pointer, Offset p, DrawingCoords c) {
    if (pointer != _pointer) return;
    _pointer = null;
    final t = _tool;
    if (t != null) {
      final tool = toolById(t);
      if (tool.stroke) {
        if (_stroke.length >= 2) {
          _place(c, [..._stroke]);
        } else {
          _stroke.clear();
          notifyListeners();
        }
        return;
      }
      final up = _anchor(p, c);
      if (tool.clicks == 1) {
        _points
          ..clear()
          ..add(_moved ? up : _downAnchor ?? up);
      } else if (_moved) {
        if (_points.length < tool.clicks) _points.add(up);
      } else if (!_addedOnDown) {
        _points.add(_downAnchor ?? up);
      }
      // Two equal points make no drawing: wait for a different one.
      if (_points.length >= 2 && _points.last == _points[_points.length - 2]) {
        _points.removeLast();
      }
      _preview = _points.isEmpty ? null : _points.last;
      if (_points.length >= tool.clicks) {
        _place(c, [..._points]);
      } else {
        notifyListeners();
      }
      return;
    }
    final drag = _drag;
    _drag = null;
    if (drag == null) return;
    _geoms.remove(drag.original.id);
    if (drag.current.body != drag.original.body) {
      _commit([DrawingChange(before: drag.original, after: drag.current)]);
    } else {
      notifyListeners();
    }
  }

  void pointerCancel(int pointer) {
    if (pointer != _pointer) return;
    _pointer = null;
    _stroke.clear();
    if (_drag != null) {
      _geoms.remove(_drag!.original.id);
      _drag = null;
    }
    notifyListeners();
  }

  /// A tap seen by the layer while no tool is picked: selects the drawing
  /// under it, or deselects.
  void tap(Offset p, DrawingCoords c) {
    if (_tool != null) return;
    select(hitTest(p, c)?.id);
  }
}

class _Drag {
  _Drag({required this.original, required this.handle, required this.current});

  final ChartDrawing original;
  final int? handle;
  ChartDrawing current;
}
