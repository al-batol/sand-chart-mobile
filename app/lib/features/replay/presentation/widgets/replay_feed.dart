import 'package:sandchart_chart/sandchart_chart.dart';

import 'package:sandchart_mobile/features/chart/domain/entities/candle.dart';
import 'package:sandchart_mobile/features/replay/presentation/bloc/replay_bloc.dart';

/// Hands the changes between two [ReplayState]s to a [ChartController] with
/// the cheapest call: a new series, older picker bars in front, or newly
/// revealed bars at the end (the last shown one may have been forming).
abstract final class ReplayFeed {
  static CandleData toData(Candle c) => CandleData(
    time: c.openTime,
    open: c.open,
    high: c.high,
    low: c.low,
    close: c.close,
    volume: c.volume,
  );

  static bool _shows(ReplayState s) =>
      s.instrument != null &&
      (s.status == ReplayStatus.picking ||
          s.status == ReplayStatus.ready ||
          s.status == ReplayStatus.starting);

  static void apply(ReplayState? prev, ReplayState cur, ChartController c) {
    final instrument = cur.instrument;
    if (!_shows(cur) || instrument == null) return;
    final bars = cur.bars;
    if (prev == null ||
        !_shows(prev) ||
        prev.seriesId != cur.seriesId ||
        prev.bars.isEmpty ||
        bars.isEmpty) {
      c.setCandles(
        bars.map(toData).toList(growable: false),
        priceScale: instrument.priceScale,
        qtyScale: instrument.qtyScale,
        atHistoryStart: cur.atHistoryStart,
      );
      return;
    }
    if (identical(prev.bars, bars)) {
      if (cur.atHistoryStart && !prev.atHistoryStart) {
        c.prependCandles(const [], atHistoryStart: true);
      } else if (prev.loadingOlder && !cur.loadingOlder) {
        c.releaseOlder();
      }
      return;
    }
    final oldFirst = prev.bars.first.openTime;
    var older = 0;
    while (older < bars.length && bars[older].openTime < oldFirst) {
      older++;
    }
    if (older > 0) {
      c.prependCandles(
        bars.sublist(0, older).map(toData).toList(growable: false),
        atHistoryStart: cur.atHistoryStart,
      );
    }
    final oldLast = prev.bars.last.openTime;
    var i = bars.length;
    while (i > older && bars[i - 1].openTime >= oldLast) {
      i--;
    }
    for (var k = i; k < bars.length; k++) {
      if (k == i && prev.bars.last == bars[k]) continue;
      c.updateLive(toData(bars[k]));
    }
  }
}
