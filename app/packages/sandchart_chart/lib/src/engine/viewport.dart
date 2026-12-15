import 'dart:math' as math;

import 'package:flutter/foundation.dart';

/// Which bars are on screen and how wide they are. Ported from upstream
/// `app/ui/src/chart/viewport.ts`.
///
/// [rightIndex] is the (fractional) bar index at the right edge of the plot;
/// it may be past the last bar, which leaves empty room before the price axis.
@immutable
class Viewport {
  const Viewport({required this.barWidth, required this.rightIndex});

  /// Width of one bar slot in logical pixels.
  final double barWidth;

  /// Bar index at the right edge of the plot.
  final double rightIndex;

  static const double minBarWidth = 1;
  static const double maxBarWidth = 60;

  Viewport copyWith({double? barWidth, double? rightIndex}) => Viewport(
    barWidth: barWidth ?? this.barWidth,
    rightIndex: rightIndex ?? this.rightIndex,
  );

  /// X of the centre of bar [index] in a plot [widthPx] wide.
  double indexToX(double index, double widthPx) =>
      widthPx - (rightIndex - index) * barWidth;

  /// Fractional bar index under [x] in a plot [widthPx] wide.
  double xToIndex(double x, double widthPx) =>
      rightIndex - (widthPx - x) / barWidth;

  /// Scales the bar width by [factor]; the index under [anchorX] stays there.
  Viewport zoomAt(double anchorX, double widthPx, double factor) {
    final w = (barWidth * factor).clamp(minBarWidth, maxBarWidth);
    final anchorIndex = xToIndex(anchorX, widthPx);
    return Viewport(
      barWidth: w,
      rightIndex: anchorIndex + (widthPx - anchorX) / w,
    );
  }

  /// Drag by [dxPx]: dragging right (positive) reveals older bars.
  Viewport panBy(double dxPx) =>
      Viewport(barWidth: barWidth, rightIndex: rightIndex - dxPx / barWidth);

  /// Inclusive integer bar range on screen, clamped to `[0, count - 1]`;
  /// `(0, -1)` when there are no bars.
  (int, int) visibleRange(double widthPx, int count) {
    if (count <= 0) return (0, -1);
    final first = xToIndex(0, widthPx).floor();
    final last = xToIndex(widthPx, widthPx).ceil();
    int clamp(int i) => math.min(count - 1, math.max(0, i));
    return (clamp(first), clamp(last));
  }

  @override
  bool operator ==(Object other) =>
      other is Viewport &&
      other.barWidth == barWidth &&
      other.rightIndex == rightIndex;

  @override
  int get hashCode => Object.hash(barWidth, rightIndex);

  @override
  String toString() => 'Viewport(barWidth: $barWidth, rightIndex: $rightIndex)';
}
