import 'dart:math' as math;

/// Linear or logarithmic price axis.
enum PriceScaleMode { linear, log }

/// Maps prices (as tick counts) to pixel rows; y = 0 is the top (max price).
/// Ported from upstream `app/ui/src/chart/scale.ts`.
class PriceScale {
  factory PriceScale(
    double min,
    double max,
    double heightPx, [
    PriceScaleMode mode = PriceScaleMode.linear,
  ]) {
    final log = mode == PriceScaleMode.log;
    final lo = log ? math.max(1, min).toDouble() : min;
    final hi = log ? math.max(1, max).toDouble() : max;
    return PriceScale._(lo, hi, heightPx, mode);
  }

  PriceScale._(this.min, this.max, this.heightPx, this.mode)
    : _lo = _forward(min, mode),
      _hi = _forward(max, mode);

  /// Effective bounds: in log mode clamped to at least 1 tick.
  final double min;
  final double max;
  final double heightPx;
  final PriceScaleMode mode;
  final double _lo;
  final double _hi;

  static double _forward(double p, PriceScaleMode mode) =>
      mode == PriceScaleMode.log ? math.log(p) : p;

  double _inverse(double v) => mode == PriceScaleMode.log ? math.exp(v) : v;

  double toY(double price) {
    final span = _hi - _lo;
    if (span == 0) return heightPx / 2;
    final p = mode == PriceScaleMode.log
        ? math.max(1, price).toDouble()
        : price;
    return (_hi - _forward(p, mode)) / span * heightPx;
  }

  double fromY(double y) {
    final span = _hi - _lo;
    return _inverse(_hi - (y / heightPx) * span);
  }

  /// At most [maxCount] round price levels inside `[min, max]`, ascending.
  List<double> ticks(int maxCount) {
    if (maxCount < 1 || !(max > min)) return const [];
    return mode == PriceScaleMode.log
        ? _logTicks(min, max, maxCount)
        : _linearTicks(min, max, maxCount);
  }
}

double _pow10(int e) => math.pow(10, e).toDouble();

double _log10(double v) => math.log(v) / math.ln10;

double _niceStep(double raw) {
  final exp = _log10(raw).floor();
  final base = _pow10(exp);
  final f = raw / base;
  final nice = f <= 1
      ? 1
      : f <= 2
      ? 2
      : f <= 5
      ? 5
      : 10;
  return nice * base;
}

double _clean(double v) => double.parse(v.toStringAsPrecision(12));

List<double> _linearTicks(double min, double max, int maxCount) {
  final step = _niceStep((max - min) / maxCount);
  final out = <double>[];
  for (var k = (min / step).ceil(); k * step <= max; k++) {
    out.add(_clean(k * step));
  }
  return out;
}

List<double> _logTicks(double min, double max, int maxCount) {
  if (min <= 0) return _linearTicks(min, max, maxCount);
  final result = _logTicksRaw(min, max, maxCount);
  return result.length < 2 ? _linearTicks(min, max, maxCount) : result;
}

List<double> _logTicksRaw(double min, double max, int maxCount) {
  final firstDecade = _log10(min).floor();
  final lastDecade = _log10(max).floor();
  for (final mantissas in const [
    [1, 2, 5],
    [1],
  ]) {
    final out = <double>[];
    for (var d = firstDecade; d <= lastDecade; d++) {
      for (final m in mantissas) {
        final v = _clean(m * _pow10(d));
        if (v >= min && v <= max) out.add(v);
      }
    }
    if (out.length <= maxCount) return out;
  }
  // Too many decades: keep every n-th power of ten.
  final stride = ((lastDecade - firstDecade + 1) / maxCount).ceil();
  final out = <double>[];
  for (var d = firstDecade; d <= lastDecade; d += stride) {
    final v = _clean(_pow10(d));
    if (v >= min && v <= max) out.add(v);
  }
  return out;
}

/// Price range covering bars `first..last` (inclusive) of [lows] / [highs]
/// and the finite [extra] range (indicator overlays), plus [padding] of the
/// span on both sides.
(double, double) autoscale(
  List<double> lows,
  List<double> highs,
  int first,
  int last, {
  double padding = 0.08,
  PriceScaleMode mode = PriceScaleMode.linear,
  (double, double)? extra,
}) {
  var min = double.infinity;
  var max = double.negativeInfinity;
  for (var i = math.max(0, first); i <= last && i < lows.length; i++) {
    final lo = lows[i];
    final hi = highs[i];
    if (lo < min) min = lo;
    if (hi > max) max = hi;
  }
  if (extra != null && extra.$1.isFinite && extra.$2.isFinite) {
    if (extra.$1 < min) min = extra.$1;
    if (extra.$2 > max) max = extra.$2;
  }
  if (min > max) return (0, 1);
  if (mode == PriceScaleMode.log) {
    final lo = math.max(1, min).toDouble();
    final hi = math.max(1, max).toDouble();
    var pad = (math.log(hi) - math.log(lo)) * padding;
    if (pad == 0) pad = 0.01;
    return (
      math.max(1, math.exp(math.log(lo) - pad)).toDouble(),
      math.exp(math.log(hi) + pad),
    );
  }
  final span = max - min;
  final pad = span > 0
      ? span * padding
      : math.max(1, max.abs() * 0.01).toDouble();
  return (min - pad, max + pad);
}
