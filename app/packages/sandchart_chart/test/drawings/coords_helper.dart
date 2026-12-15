import 'dart:typed_data';
import 'dart:ui';

import 'package:sandchart_chart/sandchart_chart.dart';

const hour = 3600000;

/// An 800 x 400 price plot: prices 0..1000 ticks top to bottom (0.4 px a
/// tick, y = (1000 - p) * 0.4), bars 10 px wide with bar 79 at the right
/// edge (x = 800 - (79 - i) * 10, so bar i is at x = 10 i + 10).
ChartFrame testFrame({
  PriceScaleMode mode = PriceScaleMode.linear,
  double min = 0,
  double max = 1000,
}) => ChartFrame(
  size: const Size(864, 424),
  plot: const Rect.fromLTWH(0, 0, 800, 400),
  priceRect: const Rect.fromLTWH(0, 0, 800, 400),
  volumeRect: null,
  priceAxis: const Rect.fromLTWH(800, 0, 64, 400),
  timeAxis: const Rect.fromLTWH(0, 400, 864, 24),
  scale: PriceScale(min, max, 400, mode),
  first: 0,
  last: 79,
  volumeMax: 0,
  viewport: const Viewport(barWidth: 10, rightIndex: 79),
);

/// Coords over [times] (hourly bars from 0 by default) with bar i's prices
/// open 400 + i, high 600 + i, low 300 + i, close 500 + i.
DrawingCoords testCoords({
  List<int>? times,
  int n = 60,
  BarStep step = const BarStep.fixed(hour),
  PriceScaleMode mode = PriceScaleMode.linear,
  double min = 0,
  double max = 1000,
}) {
  final t = times ?? [for (var i = 0; i < n; i++) i * hour];
  return DrawingCoords(
    frame: testFrame(mode: mode, min: min, max: max),
    times: Float64List.fromList([for (final v in t) v.toDouble()]),
    count: t.length,
    step: step,
    priceScale: 2,
    ohlc: (i) => (400.0 + i, 600.0 + i, 300.0 + i, 500.0 + i),
  );
}
