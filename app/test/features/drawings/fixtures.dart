import 'dart:convert';

import 'package:sandchart_mobile/features/chart/domain/entities/instrument.dart';
import 'package:sandchart_mobile/features/drawings/domain/entities/drawing.dart';

const btc = InstrumentId.binance('BTCUSDT');

/// A stored horizontal line at [p] ticks.
Drawing hline(String id, {int p = 10000, int z = 0, int color = 0}) => Drawing(
  id: id,
  instrument: btc,
  priceScale: 2,
  bodyJson: jsonEncode({'kind': 'hline', 'p': p}),
  color: color,
  z: z,
);

/// A stored long position from [entry] ticks at time [t].
Drawing long(String id, {int t = 1000, int entry = 10000}) => Drawing(
  id: id,
  instrument: btc,
  priceScale: 2,
  bodyJson: jsonEncode({
    'kind': 'position',
    'side': 'long',
    'entry': {'t': t, 'p': entry},
    'stop': entry - 100,
    'take': entry + 200,
    'endT': t + 3600000,
  }),
  z: 1,
);
