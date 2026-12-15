import 'package:sandchart_bridge/sandchart_bridge.dart';

import 'package:sandchart_mobile/features/chart/domain/entities/candle.dart';
import 'package:sandchart_mobile/features/chart/domain/entities/candle_page.dart';
import 'package:sandchart_mobile/features/chart/domain/entities/instrument.dart';
import 'package:sandchart_mobile/features/chart/domain/entities/last_chart.dart';
import 'package:sandchart_mobile/features/chart/domain/entities/live_update.dart';
import 'package:sandchart_mobile/features/chart/domain/entities/timeframe.dart';

/// Bridge DTOs to chart entities. Ticks are copied as they are.
abstract final class ChartMappers {
  static Candle candle(CandleDto d) => Candle(
    openTime: d.openTime,
    open: d.open,
    high: d.high,
    low: d.low,
    close: d.close,
    volume: d.volume,
  );

  static Instrument instrument(InstrumentDto d) => Instrument(
    id: InstrumentId(source: d.source, symbol: d.symbol),
    base: d.base,
    quote: d.quote,
    priceScale: d.priceScale,
    qtyScale: d.qtyScale,
  );

  static CandlePage page(ChartPageDto d) => CandlePage(
    instrument: instrument(d.instrument),
    candles: d.candles.map(candle).toList(growable: false),
    atHistoryStart: d.atHistoryStart,
    warning: d.warning,
    moduleOff: d.moduleOff,
  );

  static LiveUpdate live(LiveEventDto d) => switch (d.kind) {
    LiveEventKind.candle => LiveTick(
      LiveCandle(candle: candle(d.candles.single), closed: d.closed),
    ),
    LiveEventKind.backfilled => LiveBackfill(
      candles: d.candles.map(candle).toList(growable: false),
      reset: d.reset,
    ),
    LiveEventKind.disconnected => const LiveDisconnected(),
  };

  /// An unknown stored timeframe falls back to 1h; an empty or malformed
  /// pair means none was opened yet.
  static LastChart lastChart(LastChartDto d) => LastChart(
    id: InstrumentId.tryParse(d.instrument),
    timeframe: Timeframe.tryParse(d.timeframe) ?? Timeframe.fallback,
    restore: d.restore,
  );
}
