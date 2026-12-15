import 'dart:math' as math;

import 'package:flutter/painting.dart';
import 'package:sandchart_chart/sandchart_chart.dart';

/// Test-only styles. Colours here mirror the app's palette roughly; the chart
/// package has no theme of its own.
ChartStyle testStyle({required bool dark}) => ChartStyle(
  background: dark ? const Color(0xFF111214) : const Color(0xFFFFFFFF),
  grid: dark ? const Color(0xFF1E2024) : const Color(0xFFF1F2F4),
  axisText: dark ? const Color(0xFFA1A1A6) : const Color(0xFF5E6168),
  axisLine: dark ? const Color(0xFF34373D) : const Color(0xFFE1E3E6),
  crosshair: dark ? const Color(0xFF8A8D93) : const Color(0xFF5E6168),
  up: const Color(0xFF26A69A),
  down: const Color(0xFFEF5350),
  volumeUp: const Color(0x5926A69A),
  volumeDown: const Color(0x59EF5350),
  lastPriceLine: dark ? const Color(0xFF4C8DFF) : const Color(0xFF1E5BD8),
  axisTextStyle: const TextStyle(fontSize: 11),
  priceAxisWidth: 64,
  timeAxisHeight: 24,
  handleSize: 28,
);

/// A deterministic random walk of [n] one-hour bars from 2026-12-01 UTC,
/// prices around 42 000.00 (scale 2), volume with qty scale 3.
List<CandleData> walk(int n, {int seed = 7}) {
  final r = math.Random(seed);
  final start = DateTime.utc(2026, 12).millisecondsSinceEpoch;
  var price = 4200000;
  return [
    for (var i = 0; i < n; i++)
      () {
        final open = price;
        final close = open + (r.nextInt(4001) - 2000);
        final high = math.max(open, close) + r.nextInt(1500);
        final low = math.min(open, close) - r.nextInt(1500);
        price = close;
        return CandleData(
          time: start + i * 3600000,
          open: open,
          high: high,
          low: low,
          close: close,
          volume: 1000 + r.nextInt(50000),
        );
      }(),
  ];
}
