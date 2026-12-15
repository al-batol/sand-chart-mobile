import 'package:sandchart_mobile/features/replay/domain/entities/replay_trading.dart';

/// Order-ticket arithmetic, exact in [BigInt] and rounded the way the engine
/// rounds (`order_cost` in the core's replay engine), so the ticket refuses
/// what the engine would refuse. Ported from desktop Sandchart's ticket.
abstract final class OrderSizing {
  /// A new trade's default stop is this share of the price away...
  static const double tradeStop = 0.015;

  /// ...and its take this many times the risk.
  static const int tradeRr = 2;

  /// The default size risks this share of the balance to the stop.
  static const double orderRisk = 0.01;

  /// 2^53 - 1: the engine keeps every number inside it.
  static const int maxTicks = 9007199254740991;

  static final BigInt _ppm = BigInt.from(1000000);

  static BigInt _pow10(int n) => BigInt.from(10).pow(n);

  static int _clamp(int v) => v.clamp(-maxTicks, maxTicks);

  /// The default stop and take of a trade on [side] entered at [price].
  static ({int stop, int take}) defaultLevels(TradeSide side, int price) {
    final risk = (price.abs() * tradeStop).round().clamp(1, maxTicks);
    final dir = side == TradeSide.long ? 1 : -1;
    return (
      stop: _clamp(price - dir * risk),
      take: _clamp(price + dir * tradeRr * risk),
    );
  }

  /// The quantity whose risk to [stop] is about [orderRisk] of [balance],
  /// rounded down, at least one tick. Balance, entry and stop are all quote
  /// price ticks, so the price scale cancels out.
  static int defaultQty({
    required int balance,
    required int entry,
    required int stop,
    required int qtyScale,
  }) {
    final distance = (entry - stop).abs();
    if (distance == 0 || balance <= 0) return 1;
    final q =
        BigInt.from(balance) *
        _pow10(qtyScale) ~/
        (BigInt.from((1 / orderRisk).round()) * BigInt.from(distance));
    if (q < BigInt.one) return 1;
    return q > BigInt.from(maxTicks) ? maxTicks : q.toInt();
  }

  /// What an order that opens or adds ties up with its fee, rounded up, in
  /// quote price ticks.
  static BigInt orderCost({
    required int qty,
    required int price,
    required int feePpm,
    required int qtyScale,
  }) {
    final unit = _pow10(qtyScale) * _ppm;
    final m =
        BigInt.from(qty) * BigInt.from(price) * (_ppm + BigInt.from(feePpm));
    return m ~/ unit + (m % unit == BigInt.zero ? BigInt.zero : BigInt.one);
  }

  /// The most whole quantity ticks [free] pays for at [price], fee included.
  static int affordableQty({
    required int free,
    required int price,
    required int feePpm,
    required int qtyScale,
  }) {
    if (free <= 0 || price <= 0) return 0;
    final q =
        BigInt.from(free) *
        _pow10(qtyScale) *
        _ppm ~/
        (BigInt.from(price) * (_ppm + BigInt.from(feePpm)));
    return q > BigInt.from(maxTicks) ? maxTicks : q.toInt();
  }

  /// Whether an order of [qty] at [price] that opens or adds fits [free].
  static bool fits({
    required int qty,
    required int price,
    required int feePpm,
    required int qtyScale,
    required int free,
  }) =>
      orderCost(qty: qty, price: price, feePpm: feePpm, qtyScale: qtyScale) <=
      BigInt.from(free);
}
