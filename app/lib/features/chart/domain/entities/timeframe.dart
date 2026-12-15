/// Candle timeframes the engine knows, in the order the picker shows them.
/// [code] is the exchange code the bridge and the routes use (`1m`, `1h`,
/// `1M` for a calendar month), matching `sandchart_core::Timeframe`.
enum Timeframe {
  m1('1m', Duration(minutes: 1)),
  m3('3m', Duration(minutes: 3)),
  m5('5m', Duration(minutes: 5)),
  m15('15m', Duration(minutes: 15)),
  m30('30m', Duration(minutes: 30)),
  h1('1h', Duration(hours: 1)),
  h2('2h', Duration(hours: 2)),
  h4('4h', Duration(hours: 4)),
  h6('6h', Duration(hours: 6)),
  h8('8h', Duration(hours: 8)),
  h12('12h', Duration(hours: 12)),
  d1('1d', Duration(days: 1)),
  d3('3d', Duration(days: 3)),
  w1('1w', Duration(days: 7)),
  mn1('1M', null);

  Timeframe(this.code, this.fixedDuration);

  /// The exchange code. Case-sensitive: `1m` is a minute, `1M` a month.
  final String code;

  /// Length of one bar; `null` for the calendar month.
  final Duration? fixedDuration;

  static const Timeframe fallback = Timeframe.h1;

  /// Case-sensitive inverse of [code]; `null` for an unknown code.
  static Timeframe? tryParse(String code) {
    for (final tf in values) {
      if (tf.code == code) return tf;
    }
    return null;
  }

  /// Approximate bar length in ms, a month counted as 31 days. For gap and
  /// staleness checks only, never for laying out bars.
  int get approxMs =>
      (fixedDuration ?? const Duration(days: 31)).inMilliseconds;
}
