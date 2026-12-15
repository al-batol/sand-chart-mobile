import 'package:flutter/foundation.dart';

/// One bar handed to the chart. Prices and volume are exact integers:
/// [open], [high], [low] and [close] count price ticks of the instrument's
/// `priceScale`, [volume] counts quantity ticks of its `qtyScale`. The chart
/// turns them into pixels only; labels are formatted from the ticks.
@immutable
class CandleData {
  const CandleData({
    required this.time,
    required this.open,
    required this.high,
    required this.low,
    required this.close,
    this.volume = 0,
  });

  /// Open time of the bar, milliseconds since the epoch, UTC.
  final int time;
  final int open;
  final int high;
  final int low;
  final int close;
  final int volume;

  bool get isUp => close >= open;

  CandleData copyWith({
    int? time,
    int? open,
    int? high,
    int? low,
    int? close,
    int? volume,
  }) => CandleData(
    time: time ?? this.time,
    open: open ?? this.open,
    high: high ?? this.high,
    low: low ?? this.low,
    close: close ?? this.close,
    volume: volume ?? this.volume,
  );

  @override
  bool operator ==(Object other) =>
      other is CandleData &&
      other.time == time &&
      other.open == open &&
      other.high == high &&
      other.low == low &&
      other.close == close &&
      other.volume == volume;

  @override
  int get hashCode => Object.hash(time, open, high, low, close, volume);

  @override
  String toString() =>
      'CandleData(time: $time, o: $open, h: $high, l: $low, c: $close, v: $volume)';
}
