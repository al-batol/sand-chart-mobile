import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

/// Everything the painters need to know about colours and sizes. The app
/// builds it from its theme (`ChartColors` + design tokens); the chart never
/// reads `Theme` itself, so it stays testable and reusable.
@immutable
class ChartStyle {
  const ChartStyle({
    required this.background,
    required this.grid,
    required this.axisText,
    required this.axisLine,
    required this.crosshair,
    required this.up,
    required this.down,
    required this.volumeUp,
    required this.volumeDown,
    required this.lastPriceLine,
    required this.axisTextStyle,
    required this.priceAxisWidth,
    required this.timeAxisHeight,
    required this.handleSize,
  });

  final Color background;
  final Color grid;
  final Color axisText;
  final Color axisLine;
  final Color crosshair;
  final Color up;
  final Color down;
  final Color volumeUp;
  final Color volumeDown;
  final Color lastPriceLine;
  final TextStyle axisTextStyle;
  final double priceAxisWidth;
  final double timeAxisHeight;
  final double handleSize;
}
