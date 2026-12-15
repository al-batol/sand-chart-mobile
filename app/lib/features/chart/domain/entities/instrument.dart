import 'package:equatable/equatable.dart';

/// Names one tradable pair of one data source, without its details.
///
/// Shared by the chart, market and alerts features: they import this file
/// from `features/chart/domain/`. The engine stores it as `source/symbol`
/// (for example in the `chart.lastInstrument` setting), see [key] and
/// [InstrumentId.tryParse].
final class InstrumentId extends Equatable {
  const InstrumentId({required this.source, required this.symbol});

  /// A Binance spot pair, the default source.
  const InstrumentId.binance(this.symbol) : source = defaultSource;

  /// The engine module that serves the pair, for example `binance`.
  final String source;

  /// The exchange symbol, for example `BTCUSDT`.
  final String symbol;

  static const String defaultSource = 'binance';

  /// `source/symbol`, the form desktop Sandchart stores.
  String get key => '$source/$symbol';

  /// Reads `source/symbol`; a bare symbol means [defaultSource]. Returns
  /// `null` for an empty or malformed text.
  static InstrumentId? tryParse(String text) {
    final value = text.trim();
    if (value.isEmpty) return null;
    final slash = value.indexOf('/');
    if (slash < 0) return InstrumentId.binance(value);
    final source = value.substring(0, slash);
    final symbol = value.substring(slash + 1);
    if (source.isEmpty || symbol.isEmpty || symbol.contains('/')) return null;
    return InstrumentId(source: source, symbol: symbol);
  }

  @override
  List<Object?> get props => [source, symbol];

  @override
  String toString() => key;
}

/// A pair with what is needed to show its prices: base and quote assets and
/// the number of decimals of price and quantity ticks.
///
/// Prices and volumes are integer ticks everywhere. `priceScale: 2` means a
/// price of `4250012` ticks is `42500.12`; format with `formatTicks`.
final class Instrument extends Equatable {
  const Instrument({
    required this.id,
    required this.base,
    required this.quote,
    required this.priceScale,
    required this.qtyScale,
  });

  final InstrumentId id;
  final String base;
  final String quote;
  final int priceScale;
  final int qtyScale;

  String get source => id.source;
  String get symbol => id.symbol;

  /// `BTC/USDT`.
  String get displayName => '$base/$quote';

  @override
  List<Object?> get props => [id, base, quote, priceScale, qtyScale];
}
