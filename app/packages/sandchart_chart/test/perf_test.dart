import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sandchart_chart/sandchart_chart.dart';
import 'package:sandchart_chart/src/render/label_cache.dart';
import 'package:sandchart_chart/src/render/layers.dart';

import 'helpers/fixtures.dart';

/// Frame budget at 60 fps.
const _budget = Duration(microseconds: 16667);

void main() {
  test('panning 1,000 bars paints every layer well inside 60 fps', () {
    const size = Size(1064, 600);
    final c = ChartController()
      ..setCandles(walk(1000), qtyScale: 3)
      ..layout(size, priceAxisWidth: 64, timeAxisHeight: 24)
      // 1 px bars: all 1,000 on screen.
      ..zoomAt(1000, 1 / 8)
      ..showCrosshair(const Offset(500, 300));
    expect(c.frame.last - c.frame.first, greaterThanOrEqualTo(990));
    final style = testStyle(dark: true);
    final cache = LabelCache();
    const scaler = TextScaler.noScaling;
    final painters = <CustomPainter>[
      BasePainter(
        controller: c,
        style: style,
        cache: cache,
        scaler: scaler,
        dpr: 3,
      ),
      LivePainter(
        controller: c,
        style: style,
        cache: cache,
        scaler: scaler,
        dpr: 3,
      ),
      CrosshairPainter(
        controller: c,
        style: style,
        cache: cache,
        scaler: scaler,
        dpr: 3,
      ),
    ];
    void frame() {
      final rec = ui.PictureRecorder();
      final canvas = Canvas(rec);
      for (final p in painters) {
        p.paint(canvas, size);
      }
      rec.endRecording().dispose();
    }

    // Warm up (JIT, label cache).
    for (var i = 0; i < 30; i++) {
      c.panBy(const Offset(3, 0));
      frame();
    }
    // Also zoom in to 8 px bars and back: different paths, same budget.
    const frames = 240;
    final sw = Stopwatch()..start();
    for (var i = 0; i < frames; i++) {
      c.panBy(Offset(i.isEven ? 3 : -3, 0));
      if (i % 60 == 0) c.zoomAt(500, i % 120 == 0 ? 2 : 0.5);
      c.updateLive(c.candles.last.copyWith(close: c.candles.last.close + 1));
      frame();
    }
    sw.stop();
    final perFrame = sw.elapsed ~/ frames;
    // Recording is a fraction of a real frame; keep it under a quarter of the
    // budget so raster has room. Printed for the PR description.
    // ignore: avoid_print
    print('chart frame (record all layers, 1,000 bars): $perFrame');
    expect(perFrame, lessThan(_budget ~/ 4));
    cache.clear();
    c.dispose();
  });
}
