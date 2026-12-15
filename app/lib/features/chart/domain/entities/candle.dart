import 'package:equatable/equatable.dart';

/// One OHLCV bar. [openTime] is ms since the Unix epoch (UTC); prices are
/// price ticks and [volume] is quantity ticks of the bar's `Instrument`
/// (see `instrument.dart`). Never converted to `double` in the domain.
final class Candle extends Equatable {
  const Candle({
    required this.openTime,
    required this.open,
    required this.high,
    required this.low,
    required this.close,
    required this.volume,
  });

  final int openTime;
  final int open;
  final int high;
  final int low;
  final int close;
  final int volume;

  bool get isBullish => close >= open;

  @override
  List<Object?> get props => [openTime, open, high, low, close, volume];
}

/// A live update of the newest candle. While [closed] is false the bar is
/// still forming and the next update replaces it.
final class LiveCandle extends Equatable {
  const LiveCandle({required this.candle, required this.closed});

  final Candle candle;
  final bool closed;

  @override
  List<Object?> get props => [candle, closed];
}
