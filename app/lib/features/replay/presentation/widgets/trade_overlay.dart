import 'package:material_ui/material_ui.dart';
import 'package:sandchart_chart/sandchart_chart.dart';

import 'package:sandchart_mobile/core/theme/tokens.dart';

import 'package:sandchart_mobile/features/replay/domain/entities/replay_trading.dart';

/// Colours of the trade overlay, from the app theme.
class TradeOverlayColors {
  const TradeOverlayColors({
    required this.profit,
    required this.risk,
    required this.entry,
    required this.order,
    required this.win,
    required this.loss,
    required this.labelText,
  });

  final Color profit;
  final Color risk;
  final Color entry;
  final Color order;
  final Color win;
  final Color loss;
  final Color labelText;
}

/// Draws the session's trades over the chart: each trade's entry and exit
/// joined by a line (green for a gain, red for a loss), the open position's
/// entry, stop and take as lines with shaded risk and reward zones, and
/// pending limits as dashed lines. Repaints with the [controller].
class TradeOverlayPainter extends CustomPainter {
  TradeOverlayPainter({
    required this.controller,
    required this.trades,
    required this.position,
    required this.orders,
    required this.colors,
    required this.labelStyle,
    required this.showClosed,
  }) : super(repaint: controller);

  final ChartController controller;
  final List<ReplayTrade> trades;
  final ReplayPosition? position;
  final List<ReplayOrder> orders;
  final TradeOverlayColors colors;
  final TextStyle labelStyle;

  /// Closed trades are drawn too, not only the open one.
  final bool showClosed;

  static const double _marker = Spacing.xs;
  static const double _zoneAlpha = 0.14;
  static const double _dash = Spacing.sm;

  /// Index of the last bar opening at or before [time] (the bar of a higher
  /// timeframe that holds it), or `null` before the first bar.
  int? indexOf(int time) {
    final bars = controller.candles;
    var lo = 0;
    var hi = bars.length;
    while (lo < hi) {
      final mid = (lo + hi) >> 1;
      if (bars[mid].time <= time) {
        lo = mid + 1;
      } else {
        hi = mid;
      }
    }
    return lo == 0 ? null : lo - 1;
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (controller.candles.isEmpty) return;
    final f = controller.frame;
    if (f.isEmpty) return;
    canvas
      ..save()
      ..clipRect(f.priceRect);
    final last = controller.candles.length - 1;
    for (final t in trades) {
      if (!showClosed && t.exit.isClosed) continue;
      _trade(canvas, f, t, last);
    }
    if (position case final p?) _position(canvas, f, p, trades);
    for (final o in orders) {
      final y = f.priceToY(o.price.toDouble());
      _dashed(canvas, 0, f.plot.right, y, colors.order);
      _label(
        canvas,
        f,
        '${o.side == OrderSide.buy ? 'B' : 'S'} #${o.id}',
        y,
        colors.order,
      );
    }
    canvas.restore();
  }

  void _trade(Canvas canvas, ChartFrame f, ReplayTrade t, int last) {
    final i = indexOf(t.entryTime);
    if (i == null) return;
    final x0 = f.indexToX(i);
    final y0 = f.priceToY(t.entryPrice.toDouble());
    final exitIndex = t.exitTime == null ? null : indexOf(t.exitTime!);
    final colour = t.pnl >= 0 ? colors.win : colors.loss;
    final fill = Paint()..color = colour;
    if (exitIndex != null && t.exitPrice != null) {
      final x1 = f.indexToX(exitIndex);
      final y1 = f.priceToY(t.exitPrice!.toDouble());
      canvas
        ..drawLine(
          Offset(x0, y0),
          Offset(x1, y1),
          Paint()
            ..color = colour
            ..strokeWidth = Sizes.dividerThickness * 1.5,
        )
        ..drawRect(
          Rect.fromCenter(
            center: Offset(x1, y1),
            width: _marker * 2,
            height: _marker * 2,
          ),
          fill,
        );
    }
    final up = t.side == TradeSide.long;
    final dir = up ? 1 : -1;
    final tri = Path()
      ..moveTo(x0, y0)
      ..lineTo(x0 - _marker, y0 + dir * _marker * 2)
      ..lineTo(x0 + _marker, y0 + dir * _marker * 2)
      ..close();
    canvas.drawPath(tri, Paint()..color = colors.entry);
  }

  void _position(
    Canvas canvas,
    ChartFrame f,
    ReplayPosition p,
    List<ReplayTrade> trades,
  ) {
    final open = trades.isEmpty ? null : trades.last;
    final i = open == null ? null : indexOf(open.entryTime);
    final left = i == null ? 0.0 : f.indexToX(i).clamp(0.0, f.plot.right);
    final right = f.plot.right;
    final yEntry = f.priceToY(p.avgEntry.toDouble());
    final yStop = f.priceToY(p.stop.toDouble());
    canvas.drawRect(
      Rect.fromLTRB(left, yEntry, right, yStop),
      Paint()..color = colors.risk.withValues(alpha: _zoneAlpha),
    );
    _line(canvas, left, right, yStop, colors.risk);
    _label(canvas, f, 'SL', yStop, colors.risk);
    if (p.take case final take?) {
      final yTake = f.priceToY(take.toDouble());
      canvas.drawRect(
        Rect.fromLTRB(left, yEntry, right, yTake),
        Paint()..color = colors.profit.withValues(alpha: _zoneAlpha),
      );
      _line(canvas, left, right, yTake, colors.profit);
      _label(canvas, f, 'TP', yTake, colors.profit);
    }
    _line(canvas, left, right, yEntry, colors.entry);
  }

  void _line(Canvas canvas, double x0, double x1, double y, Color colour) =>
      canvas.drawLine(
        Offset(x0, y),
        Offset(x1, y),
        Paint()
          ..color = colour
          ..strokeWidth = Sizes.dividerThickness,
      );

  void _dashed(Canvas canvas, double x0, double x1, double y, Color colour) {
    final paint = Paint()
      ..color = colour
      ..strokeWidth = Sizes.dividerThickness;
    for (var x = x0; x < x1; x += _dash * 2) {
      canvas.drawLine(
        Offset(x, y),
        Offset((x + _dash).clamp(x0, x1), y),
        paint,
      );
    }
  }

  void _label(
    Canvas canvas,
    ChartFrame f,
    String text,
    double y,
    Color colour,
  ) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: labelStyle.copyWith(color: colors.labelText),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    const pad = Spacing.xs;
    final rect = Rect.fromLTWH(
      f.plot.right - tp.width - pad * 3,
      y - tp.height / 2 - pad / 2,
      tp.width + pad * 2,
      tp.height + pad,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(pad)),
      Paint()..color = colour,
    );
    tp
      ..paint(canvas, Offset(rect.left + pad, rect.top + pad / 2))
      ..dispose();
  }

  @override
  bool shouldRepaint(TradeOverlayPainter old) =>
      !identical(old.trades, trades) ||
      old.position != position ||
      !identical(old.orders, orders) ||
      old.colors != colors ||
      old.showClosed != showClosed;
}
