import 'package:sandchart_bridge/sandchart_bridge.dart';

import 'package:sandchart_mobile/features/alerts/domain/entities/price_alert.dart';
import 'package:sandchart_mobile/features/chart/domain/entities/instrument.dart';

const btc = InstrumentId.binance('BTCUSDT');

final PriceAlert activeAlert = PriceAlert(
  id: 'a1',
  instrument: btc,
  priceScale: 2,
  target: const PriceTarget(4250012),
  direction: AlertDirection.above,
  active: true,
  createdAt: DateTime.utc(2026, 12, 15, 9),
);

final PriceAlert firedAlert = PriceAlert(
  id: 'a2',
  instrument: const InstrumentId.binance('ETHUSDT'),
  priceScale: 2,
  target: const PriceTarget(312000),
  direction: AlertDirection.below,
  active: false,
  createdAt: DateTime.utc(2026, 12, 15, 9),
  triggeredAt: DateTime.utc(2026, 12, 15, 10),
  triggeredPrice: 311950,
);

const newAlert = NewAlert(
  instrument: btc,
  priceScale: 1,
  target: PriceTarget(425001),
  direction: AlertDirection.above,
);

AlertDto activeDto() => AlertDto(
  id: 'a1',
  source: 'binance',
  symbol: 'BTCUSDT',
  priceScale: 2,
  kind: const AlertKindDto(price: 4250012),
  direction: AlertDirectionDto.above,
  active: true,
  createdAt: DateTime.utc(2026, 12, 15, 9).millisecondsSinceEpoch,
);
