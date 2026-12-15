import 'package:sandchart_chart/sandchart_chart.dart';

import 'package:sandchart_mobile/features/chart/domain/entities/candle.dart';
import 'package:sandchart_mobile/features/chart/presentation/bloc/chart_bloc.dart';

/// Hands the changes between two [ChartState]s to a [ChartController] with
/// the cheapest call: a whole new series, older bars in front, or live bars
/// at the end. The BLoC owns the data; the controller owns the frame-rate
/// view state (viewport, crosshair), so it is never rebuilt from scratch on
/// a tick.
abstract final class ChartFeed {
  static CandleData toData(Candle c) => CandleData(
    time: c.openTime,
    open: c.open,
    high: c.high,
    low: c.low,
    close: c.close,
    volume: c.volume,
  );

  static void apply(ChartState? prev, ChartState cur, ChartController c) {
    final instrument = cur.instrument;
    if (cur.status != ChartStatus.ready || instrument == null) return;
    final candles = cur.candles;
    final needsReset =
        prev == null ||
        prev.status != ChartStatus.ready ||
        prev.seriesId != cur.seriesId ||
        prev.candles.isEmpty ||
        candles.isEmpty;
    if (needsReset) {
      c.setCandles(
        candles.map(toData).toList(growable: false),
        priceScale: instrument.priceScale,
        qtyScale: instrument.qtyScale,
        atHistoryStart: cur.atHistoryStart,
      );
      return;
    }
    if (identical(prev.candles, candles)) {
      _older(prev, cur, c);
      return;
    }

    // Older bars put in front by a page load.
    final oldFirst = prev.candles.first.openTime;
    var older = 0;
    while (older < candles.length && candles[older].openTime < oldFirst) {
      older++;
    }
    if (older > 0) {
      c.prependCandles(
        candles.sublist(0, older).map(toData).toList(growable: false),
        atHistoryStart: cur.atHistoryStart,
      );
    } else {
      _older(prev, cur, c);
    }

    // Live bars: the last bar shown before, and every newer one.
    final oldLast = prev.candles.last.openTime;
    var i = candles.length;
    while (i > older && candles[i - 1].openTime >= oldLast) {
      i--;
    }
    for (var k = i; k < candles.length; k++) {
      final bar = candles[k];
      // Unchanged bars cost nothing; the forming bar changes on every tick.
      if (k == i && prev.candles.last == bar) continue;
      c.updateLive(toData(bar));
    }
  }

  /// Answers a pending older-page request that brought no bars.
  static void _older(ChartState prev, ChartState cur, ChartController c) {
    if (cur.atHistoryStart && !prev.atHistoryStart) {
      c.prependCandles(const [], atHistoryStart: true);
    } else if (cur.olderFailures != prev.olderFailures) {
      c.releaseOlder();
    }
  }
}
