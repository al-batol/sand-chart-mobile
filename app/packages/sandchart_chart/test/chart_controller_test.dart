import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sandchart_chart/sandchart_chart.dart';

const hour = 3600000;

List<CandleData> bars(int n, {int startIndex = 0}) => [
  for (var i = startIndex; i < startIndex + n; i++)
    CandleData(
      time: i * hour,
      open: 1000 + i,
      high: 1010 + i,
      low: 990 + i,
      close: 1005 + i,
      volume: 10 + i,
    ),
];

/// 864 x 424 widget with a 64 px price axis and 24 px time axis: an 800 x 400
/// plot.
ChartController laidOut([List<CandleData>? data]) {
  final c = ChartController();
  if (data != null) c.setCandles(data);
  c.layout(const Size(864, 424), priceAxisWidth: 64, timeAxisHeight: 24);
  return c;
}

void main() {
  group('data', () {
    test('setCandles resets the view to the latest bar plus margin', () {
      final c = laidOut(bars(300));
      expect(c.candles.length, 300);
      expect(c.viewport.rightIndex, 299 + ChartController.rightMarginBars);
      expect(c.viewport.barWidth, ChartController.defaultBarWidth);
      expect(c.isAtLatest, isTrue);
    });

    test('prependCandles keeps the same bars on screen', () {
      final c = laidOut(bars(300, startIndex: 500));
      final before = c.frame;
      final firstTime = c.candles[before.first].time;
      c.prependCandles(bars(200, startIndex: 300));
      expect(c.candles.length, 500);
      expect(c.candles.first.time, 300 * hour);
      expect(c.candles[c.frame.first].time, firstTime);
    });

    test('prependCandles ignores bars not older and marks history start', () {
      final c = laidOut(bars(10, startIndex: 5))
        ..prependCandles(bars(3, startIndex: 5));
      expect(c.candles.length, 10);
      expect(c.atHistoryStart, isTrue);
    });

    test('updateLive replaces the same bar and appends a newer one', () {
      final c = laidOut(bars(100));
      final last = c.candles.last;
      c.updateLive(last.copyWith(close: 2000, high: 2000));
      expect(c.candles.length, 100);
      expect(c.candles.last.close, 2000);
      final rightBefore = c.viewport.rightIndex;
      c.updateLive(last.copyWith(time: last.time + hour));
      expect(c.candles.length, 101);
      // Following: the view moved one bar.
      expect(c.viewport.rightIndex, rightBefore + 1);
      // Older bars are ignored.
      c.updateLive(last.copyWith(time: 0));
      expect(c.candles.length, 101);
    });

    test('updateLive does not follow when scrolled back', () {
      final c = laidOut(bars(300))..panBy(const Offset(800, 0));
      expect(c.isAtLatest, isFalse);
      final right = c.viewport.rightIndex;
      c.updateLive(c.candles.last.copyWith(time: 300 * hour));
      expect(c.viewport.rightIndex, right);
    });

    test('a tick inside the range repaints only the live layer', () {
      final c = laidOut(bars(100));
      c.markBasePainted(c.frame);
      var base = 0;
      var live = 0;
      c.baseLayer.addListener(() => base++);
      c.liveLayer.addListener(() => live++);
      final last = c.candles.last;
      c.updateLive(last.copyWith(close: last.close - 1));
      expect((base, live), (0, 1));
      // A new high moves the autoscale: the base repaints too.
      c.updateLive(last.copyWith(high: last.high + 500));
      expect((base, live), (1, 2));
    });
  });

  group('viewport', () {
    test('pan right reveals older bars and is clamped', () {
      final c = laidOut(bars(300))..panBy(const Offset(80, 0));
      expect(c.viewport.rightIndex, 304 - 10);
      c.panBy(const Offset(100000, 0));
      expect(c.viewport.rightIndex, ChartController.keepVisibleBars);
      c.panBy(const Offset(-100000, 0));
      // 800 px / 8 px = 100 bars; keep 5 visible.
      expect(c.viewport.rightIndex, 299 + 100 - 5);
    });

    test('zoomAt scales bar width around the anchor', () {
      final c = laidOut(bars(300));
      final anchor = c.viewport.xToIndex(400, 800);
      c.zoomAt(400, 2);
      expect(c.viewport.barWidth, 16);
      expect(c.viewport.xToIndex(400, 800), closeTo(anchor, 1e-9));
    });

    test('scalePrice turns autoscale off; double-tap reset brings it back', () {
      final c = laidOut(bars(300));
      final s = c.frame.scale;
      c.scalePrice(2);
      expect(c.autoScale, isFalse);
      final m = c.frame.scale;
      expect(m.max - m.min, closeTo((s.max - s.min) * 2, 1e-6));
      // Manual range: a vertical pan moves prices.
      c.panBy(const Offset(0, 100));
      expect(c.frame.scale.max, greaterThan(m.max));
      c.resetPriceScale();
      expect(c.autoScale, isTrue);
      expect(c.frame.scale.max, s.max);
    });

    test('frame splits plot, volume pane and axes', () {
      final c = laidOut(bars(300))..volumeMode = VolumeMode.pane;
      final f = c.frame;
      expect(f.plot, const Rect.fromLTWH(0, 0, 800, 400));
      expect(f.volumeRect, const Rect.fromLTWH(0, 320, 800, 80));
      expect(f.priceRect.height, 320);
      expect(f.priceAxis.left, 800);
      expect(f.timeAxis.top, 400);
      // Visible: rightIndex 304, 100 bars -> 204..299.
      expect((f.first, f.last), (204, 299));
      expect(f.volumeMax, 10 + 299);
      c.volumeMode = VolumeMode.hidden;
      expect(c.frame.volumeRect, isNull);
    });
  });

  group('onNeedOlder', () {
    test('fires near the first bar once until answered', () async {
      final c = laidOut(bars(150));
      var calls = 0;
      c
        ..onNeedOlder = (() => calls++)
        ..panBy(const Offset(10, 0));
      expect(calls, 1);
      c.panBy(const Offset(10, 0));
      expect(calls, 1);
      c.releaseOlder();
      await Future<void>.delayed(Duration.zero);
      expect(calls, 2);
      c
        ..prependCandles(const [])
        ..panBy(const Offset(10, 0));
      expect(calls, 2, reason: 'start of history');
    });

    test('does not fire far from the first bar', () {
      final c = laidOut(bars(1000));
      var calls = 0;
      c
        ..onNeedOlder = (() => calls++)
        ..panBy(const Offset(10, 0));
      expect(calls, 0);
    });
  });

  group('crosshair', () {
    test('snaps to the bar under the finger', () {
      final c = laidOut(bars(300))..showCrosshair(const Offset(797, 200));
      final ch = c.crosshair.value!;
      // x 797 -> index 304 - 3/8 = 303.6 -> 304, past the data.
      expect(ch.index, isNull);
      c.showCrosshair(const Offset(750, 200));
      // 304 - 50/8 = 297.75 -> 298, at x = 800 - 6*8 = 752.
      expect(c.crosshair.value!.index, 298);
      expect(c.crosshair.value!.position.dx, 752);
      expect(c.crosshair.value!.candle, c.candles[298]);
      c.hideCrosshair();
      expect(c.crosshair.value, isNull);
    });
  });

  test('price axis grows to fit long prices', () {
    final c = ChartController()
      ..setCandles(bars(10))
      // 10 px per character: '10.14' is 5 long, measured as 6 digits.
      ..layout(
        const Size(864, 424),
        priceAxisWidth: 64,
        timeAxisHeight: 24,
        measureLabel: (s) => s.length * 10.0,
        labelStyleKey: 1,
      );
    expect(c.frame.priceAxis.width, 60 + 2 * ChartController.axisLabelPad);
    expect(c.frame.plot.width, 864 - 72);
  });

  test('Heikin Ashi type shows derived bars', () {
    final c = laidOut(bars(10))..chartType = ChartType.heikinAshi;
    expect(identical(c.shown, c.series), isFalse);
    // Bar 0: close (1000+1010+990+1005)/4.
    expect(c.shown.close[0], 1001.25);
  });
}
