import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import 'package:sandchart_chart/src/chart_controller.dart';
import 'package:sandchart_chart/src/drawings/model.dart';
import 'package:sandchart_chart/src/engine/price_scale.dart';

/// A bar step: fixed ms, or a calendar month (1M bars open on the 1st, UTC).
@immutable
class BarStep {
  const BarStep.fixed(this.ms) : month = false;
  const BarStep.month() : ms = 0, month = true;

  /// Length of a fixed step in ms; 0 for [month].
  final int ms;
  final bool month;

  @override
  bool operator ==(Object other) =>
      other is BarStep && other.ms == ms && other.month == month;

  @override
  int get hashCode => Object.hash(ms, month);
}

/// `t` moved by [n] whole months in UTC; a day past the target month's end is
/// clamped to it.
int _addMonths(int t, int n) {
  final d = DateTime.fromMillisecondsSinceEpoch(t, isUtc: true);
  final m = d.month - 1 + n;
  final y = d.year + (m / 12).floor();
  final mm = m % 12 + 1;
  final days = DateTime.utc(y, mm + 1, 0).day;
  return DateTime.utc(
    y,
    mm,
    math.min(d.day, days),
    d.hour,
    d.minute,
    d.second,
    d.millisecond,
  ).millisecondsSinceEpoch;
}

/// `t` plus [n] (fractional) steps; part of a month counts by its length.
double addSteps(num t, double n, BarStep step) {
  if (!step.month) return t + n * step.ms;
  final whole = n.floor();
  final a = _addMonths(t.round(), whole);
  if (whole == n) return a.toDouble();
  return a + (n - whole) * (_addMonths(t.round(), whole + 1) - a);
}

/// How many (fractional) steps lead from [from] to [t]; inverse of [addSteps].
double stepsBetween(int from, num t, BarStep step) {
  if (!step.month) return (t - from) / step.ms;
  final a = DateTime.fromMillisecondsSinceEpoch(from, isUtc: true);
  final b = DateTime.fromMillisecondsSinceEpoch(t.round(), isUtc: true);
  var m = (b.year - a.year) * 12 + b.month - a.month;
  while (_addMonths(from, m) > t) {
    m--;
  }
  while (_addMonths(from, m + 1) <= t) {
    m++;
  }
  final lo = _addMonths(from, m);
  return m + (t - lo) / (_addMonths(from, m + 1) - lo);
}

/// Anchor space (ms, ticks) to logical px of the chart for one frame, and
/// back. The price plot's top-left corner is (0, 0) of the chart widget.
///
/// Time maps to a fractional bar index: an integer on a bar's open time,
/// linear between two bars (a gap in the data counts as one bar), and
/// extrapolated by [step] before the first and after the last bar. Ported
/// from upstream `drawings/geometry.ts` `Coords`.
class DrawingCoords {
  DrawingCoords({
    required this.frame,
    required this.times,
    required this.count,
    required this.step,
    this.priceScale = 0,
    this.ohlc,
  });

  /// From a [ChartController]'s current frame and bars.
  factory DrawingCoords.of(ChartController c, BarStep step) => DrawingCoords(
    frame: c.frame,
    times: c.series.time,
    count: c.series.count,
    step: step,
    priceScale: c.priceScale,
    ohlc: (i) {
      final s = c.series;
      return (s.open[i], s.high[i], s.low[i], s.close[i]);
    },
  );

  final ChartFrame frame;

  /// Bar open times, oldest first; the first [count] are valid.
  final List<double> times;
  final int count;
  final BarStep step;

  /// Price decimals, for labels.
  final int priceScale;

  /// Open, high, low and close of bar `i` as drawn; used by the magnet.
  final (double, double, double, double) Function(int i)? ohlc;

  double get plotW => frame.priceRect.width;
  double get priceH => frame.priceRect.height;
  bool get logScale => frame.scale.mode == PriceScaleMode.log;

  /// `t` plus [n] bar steps.
  double addBars(int t, double n) => addSteps(t, n, step);

  /// Largest i with `times[i] <= t`, or -1 before the first bar.
  int _atOrBefore(num t) {
    if (t < times.first) return -1;
    var lo = 0;
    var hi = count - 1;
    while (lo < hi) {
      final mid = (lo + hi + 1) >> 1;
      if (times[mid] <= t) {
        lo = mid;
      } else {
        hi = mid - 1;
      }
    }
    return lo;
  }

  /// Fractional bar index of time [t]; NaN without bars.
  double index(num t) {
    if (count == 0) return double.nan;
    final i = _atOrBefore(t);
    if (i < 0) return stepsBetween(times.first.round(), t, step);
    if (i == count - 1) return i + stepsBetween(times[i].round(), t, step);
    return i + (t - times[i]) / (times[i + 1] - times[i]);
  }

  /// Time of a (fractional) bar index; the inverse of [index].
  double timeAt(double index) {
    if (count == 0) return double.nan;
    if (index <= 0) return addSteps(times.first, index, step);
    final last = count - 1;
    if (index >= last) return addSteps(times[last], index - last, step);
    final i = index.floor();
    return times[i] + (index - i) * (times[i + 1] - times[i]);
  }

  /// Index of the loaded bar whose slot contains [x], or -1.
  int barAt(double x) {
    final i = frame.xToIndex(x).round();
    return i >= 0 && i < count ? i : -1;
  }

  double x(num t) => frame.indexToX(index(t));

  /// Time at [x], whole ms.
  int t(double x) => timeAt(frame.xToIndex(x)).round();

  double y(num p) => frame.priceToY(p.toDouble());

  /// Price at [y], whole ticks within ±[maxTicks] (at least 1 on a log scale).
  int p(double y) {
    final v = frame.yToPrice(y);
    if (!v.isFinite) return logScale ? 1 : 0;
    return v.round().clamp(logScale ? 1 : -maxTicks, maxTicks);
  }

  /// The anchor under a point.
  Anchor anchorAt(double x, double y) => Anchor(t(x), p(y));

  /// One bar step on screen is one step of time from [t0] to [t1]: a fixed
  /// step and no gap in the bars between them, so a line straight in time is
  /// straight on screen.
  bool steady(num t0, num t1) {
    if (step.month) return false;
    return ((index(t1) - index(t0)) * step.ms - (t1 - t0)).abs() <=
        step.ms * 1e-6;
  }
}
