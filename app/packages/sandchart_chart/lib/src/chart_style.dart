import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

/// Everything the painters need to know about colours and sizes. The app
/// builds it from its theme (`ChartColors` + design tokens); the chart never
/// reads `Theme` itself, so it stays testable and reusable.
///
/// The optional colours fall back to the required ones, so an app that only
/// sets those still gets a complete chart.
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
    this._upWick,
    this._downWick,
    this._seriesLine,
    this._crosshairLabel,
    this._crosshairLabelText,
    this._lastPriceText,
    this.areaOpacity = 0.12,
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

  /// Fill opacity under the area chart's line.
  final double areaOpacity;

  final Color? _upWick;
  final Color? _downWick;
  final Color? _seriesLine;
  final Color? _crosshairLabel;
  final Color? _crosshairLabelText;
  final Color? _lastPriceText;

  Color get upWick => _upWick ?? up;
  Color get downWick => _downWick ?? down;

  /// Line and area chart types.
  Color get seriesLine => _seriesLine ?? axisText;

  /// Background of the crosshair labels on both axes.
  Color get crosshairLabel => _crosshairLabel ?? crosshair;
  Color get crosshairLabelText => _crosshairLabelText ?? background;

  /// Text on the last-price label (its background is [lastPriceLine]).
  Color get lastPriceText => _lastPriceText ?? background;

  @override
  bool operator ==(Object other) =>
      other is ChartStyle &&
      other.background == background &&
      other.grid == grid &&
      other.axisText == axisText &&
      other.axisLine == axisLine &&
      other.crosshair == crosshair &&
      other.up == up &&
      other.down == down &&
      other.volumeUp == volumeUp &&
      other.volumeDown == volumeDown &&
      other.lastPriceLine == lastPriceLine &&
      other.axisTextStyle == axisTextStyle &&
      other.priceAxisWidth == priceAxisWidth &&
      other.timeAxisHeight == timeAxisHeight &&
      other.handleSize == handleSize &&
      other.areaOpacity == areaOpacity &&
      other._upWick == _upWick &&
      other._downWick == _downWick &&
      other._seriesLine == _seriesLine &&
      other._crosshairLabel == _crosshairLabel &&
      other._crosshairLabelText == _crosshairLabelText &&
      other._lastPriceText == _lastPriceText;

  @override
  int get hashCode => Object.hashAll([
    background, grid, axisText, axisLine, crosshair, up, down, volumeUp, //
    volumeDown, lastPriceLine, axisTextStyle, priceAxisWidth, timeAxisHeight,
    handleSize, areaOpacity, _upWick, _downWick, _seriesLine, _crosshairLabel,
    _crosshairLabelText, _lastPriceText,
  ]);
}
