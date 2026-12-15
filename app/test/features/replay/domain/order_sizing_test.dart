import 'package:flutter_test/flutter_test.dart';

import 'package:sandchart_mobile/features/replay/domain/entities/order_sizing.dart';
import 'package:sandchart_mobile/features/replay/domain/entities/replay_trading.dart';

void main() {
  group('defaultLevels', () {
    test('a long risks 1.5 % for twice that', () {
      // 1.5 % of 10 000 is 150.
      expect(OrderSizing.defaultLevels(TradeSide.long, 10000), (
        stop: 9850,
        take: 10300,
      ));
    });

    test('a short mirrors it', () {
      expect(OrderSizing.defaultLevels(TradeSide.short, 10000), (
        stop: 10150,
        take: 9700,
      ));
    });

    test('the risk is at least one tick', () {
      expect(OrderSizing.defaultLevels(TradeSide.long, 10), (
        stop: 9,
        take: 12,
      ));
    });
  });

  group('defaultQty', () {
    test('risks 1 % of the balance to the stop', () {
      // 1 000 000 / (100 × 10) = 1 000 quantity ticks at qty scale 0.
      expect(
        OrderSizing.defaultQty(
          balance: 1000000,
          entry: 100,
          stop: 90,
          qtyScale: 0,
        ),
        1000,
      );
      // qty scale 3 multiplies the ticks by 1 000.
      expect(
        OrderSizing.defaultQty(
          balance: 1000000,
          entry: 100,
          stop: 90,
          qtyScale: 3,
        ),
        1000000,
      );
    });

    test('is at least one tick, also without a distance', () {
      expect(
        OrderSizing.defaultQty(balance: 1, entry: 100, stop: 1, qtyScale: 0),
        1,
      );
      expect(
        OrderSizing.defaultQty(
          balance: 1000,
          entry: 100,
          stop: 100,
          qtyScale: 0,
        ),
        1,
      );
    });
  });

  group('cost', () {
    test('rounds the fee up like the engine', () {
      // 10 × 100 × 1.001 = 1001 exactly.
      expect(
        OrderSizing.orderCost(qty: 10, price: 100, feePpm: 1000, qtyScale: 0),
        BigInt.from(1001),
      );
      // 3 × 333 × 1.001 = 999.999 → 1000.
      expect(
        OrderSizing.orderCost(qty: 3, price: 333, feePpm: 1000, qtyScale: 0),
        BigInt.from(1000),
      );
      // qty 1 at qty scale 2 is 0.01 of a unit: 0.01 × 100 = 1.
      expect(
        OrderSizing.orderCost(qty: 1, price: 100, feePpm: 0, qtyScale: 2),
        BigInt.one,
      );
    });

    test('affordable quantity is the inverse, rounded down', () {
      expect(
        OrderSizing.affordableQty(
          free: 1001,
          price: 100,
          feePpm: 1000,
          qtyScale: 0,
        ),
        10,
      );
      expect(
        OrderSizing.affordableQty(
          free: 1000,
          price: 100,
          feePpm: 1000,
          qtyScale: 0,
        ),
        9,
      );
      expect(
        OrderSizing.affordableQty(free: 0, price: 100, feePpm: 0, qtyScale: 0),
        0,
      );
    });

    test('fits compares with the free funds', () {
      expect(
        OrderSizing.fits(
          qty: 10,
          price: 100,
          feePpm: 1000,
          qtyScale: 0,
          free: 1001,
        ),
        isTrue,
      );
      expect(
        OrderSizing.fits(
          qty: 10,
          price: 100,
          feePpm: 1000,
          qtyScale: 0,
          free: 1000,
        ),
        isFalse,
      );
    });

    test('stays exact past 2^53 intermediate products', () {
      // 9e15 × 9e15 overflows a double; BigInt keeps it.
      expect(
        OrderSizing.orderCost(
          qty: 9000000000000000,
          price: 9000000000000000,
          feePpm: 0,
          qtyScale: 18,
        ),
        BigInt.from(81000000000000),
      );
    });
  });

  test('order sides open their trade side', () {
    expect(OrderSide.buy.opens, TradeSide.long);
    expect(OrderSide.sell.opens, TradeSide.short);
    expect(TradeExit.take.isClosed, isTrue);
    expect(TradeExit.open.isClosed, isFalse);
    expect(TradeExit.unfinished.isClosed, isFalse);
  });
}
