import 'package:flutter_test/flutter_test.dart';
import 'package:sandchart_chart/sandchart_chart.dart';
import 'package:sandchart_chart/src/engine/series.dart';

CandleData c(int t, int o, int h, int l, int cl, [int v = 0]) =>
    CandleData(time: t, open: o, high: h, low: l, close: cl, volume: v);

void main() {
  test('assign, prepend and append keep order and grow', () {
    final s = Series(2)
      ..assign([c(3, 1, 2, 0, 1), c(4, 1, 2, 0, 2)])
      ..prepend([c(1, 5, 6, 4, 5), c(2, 6, 7, 5, 6)])
      ..append(c(5, 2, 3, 1, 3));
    expect(s.count, 5);
    expect(s.time.sublist(0, 5), [1, 2, 3, 4, 5]);
    expect(s.close.sublist(0, 5), [5, 6, 1, 2, 3]);
  });

  test('Heikin Ashi by hand', () {
    final src = Series()..assign([c(1, 10, 14, 8, 12), c(2, 12, 16, 11, 15)]);
    final out = Series(0);
    fillHeikinAshi(src, out, 0);
    // Bar 0: close (10+14+8+12)/4 = 11, open (10+12)/2 = 11.
    expect(out.close[0], 11);
    expect(out.open[0], 11);
    expect(out.high[0], 14);
    expect(out.low[0], 8);
    // Bar 1: close (12+16+11+15)/4 = 13.5, open (11+11)/2 = 11.
    expect(out.close[1], 13.5);
    expect(out.open[1], 11);
    expect(out.high[1], 16);
    expect(out.low[1], 11);
  });
}
