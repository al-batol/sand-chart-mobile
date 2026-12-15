import 'dart:math' as math;
import 'dart:typed_data';

import 'package:sandchart_chart/src/candle_data.dart';

/// Candles in columns of doubles (tick units), so a frame reads them without
/// allocating. Only the first [count] entries are valid. Ported from the
/// `Series` of upstream `render.ts`.
class Series {
  Series([int capacity = 256])
    : time = Float64List(capacity),
      open = Float64List(capacity),
      high = Float64List(capacity),
      low = Float64List(capacity),
      close = Float64List(capacity),
      volume = Float64List(capacity);

  Float64List time;
  Float64List open;
  Float64List high;
  Float64List low;
  Float64List close;
  Float64List volume;
  int count = 0;

  int get capacity => time.length;

  void ensureCapacity(int n) {
    if (n <= capacity) return;
    final cap = math.max(n, capacity * 2);
    Float64List grow(Float64List a) => Float64List(cap)..setRange(0, count, a);
    time = grow(time);
    open = grow(open);
    high = grow(high);
    low = grow(low);
    close = grow(close);
    volume = grow(volume);
  }

  void setAt(int i, CandleData c) {
    time[i] = c.time.toDouble();
    open[i] = c.open.toDouble();
    high[i] = c.high.toDouble();
    low[i] = c.low.toDouble();
    close[i] = c.close.toDouble();
    volume[i] = c.volume.toDouble();
  }

  /// Replaces everything with [candles].
  void assign(List<CandleData> candles) {
    count = 0;
    ensureCapacity(candles.length);
    for (var i = 0; i < candles.length; i++) {
      setAt(i, candles[i]);
    }
    count = candles.length;
  }

  /// Puts [older] in front of the current bars.
  void prepend(List<CandleData> older) {
    final n = older.length;
    if (n == 0) return;
    final total = count + n;
    final cap = math.max(total, capacity);
    Float64List shift(Float64List a) => Float64List(cap)..setRange(n, total, a);
    time = shift(time);
    open = shift(open);
    high = shift(high);
    low = shift(low);
    close = shift(close);
    volume = shift(volume);
    for (var i = 0; i < n; i++) {
      setAt(i, older[i]);
    }
    count = total;
  }

  void append(CandleData c) {
    ensureCapacity(count + 1);
    setAt(count, c);
    count++;
  }
}

/// Heikin Ashi bars of [src] from index [from] into [out], as floats in tick
/// units: close = (O + H + L + C) / 4, open = mean of the previous HA open
/// and close (of the first bar's open and close for bar 0); high and low take
/// in the open and close. Ported from upstream `types/heikin.ts`.
void fillHeikinAshi(Series src, Series out, int from) {
  out
    ..ensureCapacity(src.count)
    ..count = src.count;
  for (var i = math.max(0, from); i < src.count; i++) {
    final o = src.open[i];
    final h = src.high[i];
    final l = src.low[i];
    final c = src.close[i];
    final close = (o + h + l + c) / 4;
    final open = i == 0
        ? (o + c) / 2
        : (out.open[i - 1] + out.close[i - 1]) / 2;
    out.time[i] = src.time[i];
    out.volume[i] = src.volume[i];
    out.open[i] = open;
    out.close[i] = close;
    out.high[i] = math.max(h, math.max(open, close));
    out.low[i] = math.min(l, math.min(open, close));
  }
}
