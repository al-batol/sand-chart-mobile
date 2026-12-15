import 'dart:math' as math;

/// Where the volume is drawn: over the bottom of the price plot, in a pane of
/// its own, or not at all.
enum VolumeMode { overlay, pane, hidden }

/// Height of the volume over the price plot: 90 px, at most a quarter of the
/// plot. Ported from upstream `volume.ts`.
double overlayVolumeHeight(double priceH) =>
    math.min(90, (priceH * 0.25).roundToDouble());

/// Height of the volume pane under the price plot: a fifth of the plot,
/// between 48 and 120 px.
double volumePaneHeight(double plotH) =>
    (plotH * 0.2).roundToDouble().clamp(48, 120).toDouble();

/// Gap over the tallest bar in the volume pane: the top scale label sits there.
const double volumePaneGap = 10;

/// Compact volume for the pane's axis: [v] in quantity ticks, as 950, 12.5K,
/// 3.46M, 1.2B.
String formatVolume(num v, int qtyScale) {
  final x = v / math.pow(10, qtyScale);
  final a = x.abs();
  final (unit, suffix) = a >= 1e9
      ? (1e9, 'B')
      : a >= 1e6
      ? (1e6, 'M')
      : a >= 1e3
      ? (1e3, 'K')
      : (1.0, '');
  final n = x / unit;
  final digits = n.abs() >= 100
      ? 0
      : n.abs() >= 10
      ? 1
      : 2;
  // Number(n.toFixed(d)) in JS: round, then drop trailing zeros.
  var s = n.toStringAsFixed(digits);
  if (s.contains('.')) {
    s = s.replaceFirst(RegExp(r'0+$'), '').replaceFirst(RegExp(r'\.$'), '');
  }
  if (s == '-0') s = '0';
  return '$s$suffix';
}
