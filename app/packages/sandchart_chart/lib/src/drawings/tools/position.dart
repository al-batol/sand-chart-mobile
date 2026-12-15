import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/painting.dart' show TextSpan;

import 'package:sandchart_chart/src/drawings/coords.dart';
import 'package:sandchart_chart/src/drawings/model.dart';
import 'package:sandchart_chart/src/drawings/tool_def.dart';

/// A new position risks this share of the entry price...
const double defaultStop = 0.015;

/// ...for this many times the risk...
const int defaultRr = 3;

/// ...and runs for this many bars.
const int defaultBars = 20;

const String _minus = '−';

int _clampTicks(int p) => p.clamp(-maxTicks, maxTicks);

/// A new position at [entry]: the stop [defaultStop] against it, the take at
/// [defaultRr] R, [defaultBars] bars of [step] long.
PositionBody defaultPosition(PositionSide side, Anchor entry, BarStep step) {
  final risk = math.max(1, (entry.p.abs() * defaultStop).round());
  final dir = side == PositionSide.long ? 1 : -1;
  return PositionBody(
    side: side,
    entry: entry,
    stop: _clampTicks(entry.p - dir * risk),
    take: _clampTicks(entry.p + dir * defaultRr * risk),
    endT: addSteps(entry.t, defaultBars.toDouble(), step).round(),
  );
}

/// Label numbers: take and stop as a share of the entry, reward over risk.
({String take, String stop, String rr}) positionStats(PositionBody b) {
  final base = b.entry.p.abs();
  final reward = (b.take - b.entry.p).abs();
  final risk = (b.entry.p - b.stop).abs();
  String pct(int v, String sign) =>
      base == 0 ? '' : '$sign${(v / base * 100).toStringAsFixed(2)}%';
  return (
    take: pct(reward, '+'),
    stop: pct(risk, _minus),
    rr: risk > 0 ? (reward / risk).toStringAsFixed(1) : '',
  );
}

class PositionGeom extends ToolGeom {
  PositionGeom({
    required this.body,
    required this.left,
    required this.right,
    required this.yEntry,
    required this.yStop,
    required this.yTake,
    required this.plotW,
    required this.priceH,
    required this.outcome,
    this.exitX,
  });

  final PositionBody body;
  final double left;
  final double right;
  final double yEntry;
  final double yStop;
  final double yTake;
  final double plotW;
  final double priceH;
  final PositionOutcome? outcome;

  /// x of the bar that decided the outcome.
  final double? exitX;

  static const double _gap = 4;
  static const double _pad = 5;
  static const double _marker = 4;

  /// A label of coloured pieces on a pill; [y] is its top.
  void _label(
    Canvas canvas,
    DrawLook look,
    List<(String, Color)> parts,
    double cx,
    double y,
  ) {
    final base = look.theme.labelStyle;
    final tp = layoutText('', base, look.textScaler)
      ..text = TextSpan(
        children: [
          for (final (s, c) in parts)
            TextSpan(
              text: s,
              style: base.copyWith(color: c),
            ),
        ],
        style: base,
      )
      ..layout();
    final w = tp.width + 2 * _pad;
    final h = tp.height + 4;
    final x = (cx - w / 2).clamp(2.0, math.max(2, plotW - w - 2)).toDouble();
    final top = y.clamp(2.0, math.max(2, priceH - h - 2)).toDouble();
    pill(canvas, Rect.fromLTWH(x, top, w, h), look.theme.background);
    tp
      ..paint(canvas, Offset(x + _pad, top + 2))
      ..dispose();
  }

  double _labelH(DrawLook look) {
    final tp = layoutText('0', look.theme.labelStyle, look.textScaler);
    final h = tp.height + 4;
    tp.dispose();
    return h;
  }

  @override
  void paint(Canvas canvas, DrawLook look) {
    final th = look.theme;
    final w = right - left;
    canvas
      ..drawRect(
        Rect.fromLTWH(left, math.min(yTake, yEntry), w, (yTake - yEntry).abs()),
        Paint()..color = th.positionProfit,
      )
      ..drawRect(
        Rect.fromLTWH(left, math.min(yStop, yEntry), w, (yStop - yEntry).abs()),
        Paint()..color = th.positionRisk,
      );
    strokePath(
      canvas,
      Path()
        ..moveTo(left, yEntry)
        ..lineTo(right, yEntry),
      look,
    );
    final lh = _labelH(look);
    final cx = (left + right) / 2;
    final takeUp = yTake < yEntry;
    final st = positionStats(body);
    final l = th.labels;
    _label(
      canvas,
      look,
      [
        ('${l.take} ', th.foreground),
        (st.take, th.up),
        (' · ${l.rr} ', th.foreground),
        (st.rr, th.up),
      ],
      cx,
      takeUp ? yTake - _gap - lh : yTake + _gap,
    );
    _label(
      canvas,
      look,
      [('${l.stop} ', th.foreground), (st.stop, th.down)],
      cx,
      takeUp ? yStop + _gap : yStop - _gap - lh,
    );

    final o = outcome;
    if (o == null) return;
    final badge = switch (o.status) {
      PositionStatus.open => <(String, Color)>[(l.open, th.foreground)],
      PositionStatus.take => [
        ('${l.take} ', th.foreground),
        ('+${o.r.toStringAsFixed(1)}R', th.up),
      ],
      PositionStatus.stop => [
        ('${l.stop} ', th.foreground),
        ('$_minus${o.r.abs().toStringAsFixed(1)}R', th.down),
      ],
    };
    final probe = layoutText(
      badge.map((e) => e.$1).join(),
      th.labelStyle,
      look.textScaler,
    );
    final bw = probe.width + 2 * _pad;
    probe.dispose();
    _label(canvas, look, badge, right + _gap + bw / 2, yEntry - lh / 2);
    final x = exitX;
    if (x != null) {
      final y = o.status == PositionStatus.take ? yTake : yStop;
      canvas
        ..drawCircle(Offset(x, y), _marker, look.fill)
        ..drawCircle(
          Offset(x, y),
          _marker,
          Paint()
            ..color = th.background
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5,
        );
      if (o.ambiguous) {
        _label(
          canvas,
          look,
          [('?', th.foreground)],
          x + _marker + 2 + _pad + 4,
          y - lh / 2,
        );
      }
    }
  }

  @override
  bool hitTest(Offset p, double tol) {
    final top = math.min(yTake, yStop);
    final bottom = math.max(yTake, yStop);
    return Rect.fromLTRB(left, top, right, bottom).inflate(tol).contains(p);
  }

  /// Stop edge, take edge (both in the middle), entry (left) and end (right).
  @override
  List<Offset> get handles {
    final mid = (left + right) / 2;
    return [
      Offset(mid, yStop),
      Offset(mid, yTake),
      Offset(left, yEntry),
      Offset(right, yEntry),
    ];
  }
}

/// A long or short position: tap the entry, then drag stop, take and end.
class PositionTool extends DrawingTool<PositionBody> {
  const PositionTool(this.side);

  final PositionSide side;

  @override
  ToolId get id => side == PositionSide.long ? ToolId.long : ToolId.short;
  @override
  String get kind => 'position';
  @override
  ToolGroup get group => ToolGroup.positions;
  @override
  int get clicks => 1;

  @override
  PositionBody create(List<Anchor> points, DrawingCoords c) =>
      defaultPosition(side, points.first, c.step);

  @override
  ToolGeom layout(PositionBody body, DrawingCoords c, PositionOutcome? o) {
    final exit = o?.exitTime;
    return PositionGeom(
      body: body,
      left: c.x(body.entry.t),
      right: c.x(body.endT),
      yEntry: c.y(body.entry.p),
      yStop: c.y(body.stop),
      yTake: c.y(body.take),
      plotW: c.plotW,
      priceH: c.priceH,
      outcome: o,
      exitX: exit == null || o?.status == PositionStatus.open
          ? null
          : c.x(exit),
    );
  }

  @override
  PositionBody moveBy(PositionBody body, Mover m) {
    final next = body.copyWith(
      entry: m.anchor(body.entry),
      stop: m.price(body.stop),
      take: m.price(body.take),
      endT: m.anchor(Anchor(body.endT, body.entry.p)).t,
    );
    return next.isValid ? next : body;
  }

  @override
  PositionBody moveHandle(PositionBody body, int index, Anchor a) {
    final e = body.entry.p;
    final long = body.isLong;
    final PositionBody next;
    switch (index) {
      case 0:
        next = body.copyWith(
          stop: long ? math.min(a.p, e - 1) : math.max(a.p, e + 1),
        );
      case 1:
        next = body.copyWith(
          take: long ? math.max(a.p, e + 1) : math.min(a.p, e - 1),
        );
      case 2:
        final lo = math.min(body.stop, body.take) + 1;
        final hi = math.max(body.stop, body.take) - 1;
        if (lo > hi) return body;
        next = body.copyWith(entry: Anchor(body.entry.t, a.p.clamp(lo, hi)));
      default:
        next = body.copyWith(endT: math.max(a.t, body.entry.t + 1));
    }
    return next.isValid ? next : body;
  }

  @override
  List<int> axisPrices(PositionBody body) => [
    body.entry.p,
    body.stop,
    body.take,
  ];
}
