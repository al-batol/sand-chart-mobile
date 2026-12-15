import 'package:flutter_test/flutter_test.dart';
import 'package:sandchart_chart/sandchart_chart.dart';

// Ported from upstream app/ui/src/chart/viewport.test.ts.
void main() {
  const v = Viewport(barWidth: 10, rightIndex: 99);

  test('indexToX and xToIndex are inverse', () {
    expect(v.xToIndex(v.indexToX(42.5, 800), 800), closeTo(42.5, 1e-9));
    expect(v.indexToX(99, 800), 800);
  });

  test('zoom keeps the anchor index', () {
    final before = v.xToIndex(300, 800);
    final z = v.zoomAt(300, 800, 1.7);
    expect(z.barWidth, closeTo(17, 1e-9));
    expect(z.xToIndex(300, 800), closeTo(before, 1e-9));
  });

  test('zoom clamps bar width', () {
    expect(v.zoomAt(100, 800, 1000).barWidth, 60);
    expect(v.zoomAt(100, 800, 0.0001).barWidth, 1);
  });

  test('pan moves right index by dx / barWidth', () {
    // Dragging right reveals older bars.
    expect(v.panBy(50).rightIndex, closeTo(94, 1e-9));
    expect(v.panBy(-25).rightIndex, closeTo(101.5, 1e-9));
  });

  test('visible range clamps to data', () {
    expect(
      const Viewport(barWidth: 10, rightIndex: 99).visibleRange(300, 100),
      (69, 99),
    );
    expect(
      const Viewport(barWidth: 10, rightIndex: 20).visibleRange(300, 100),
      (0, 20),
    );
    expect(
      const Viewport(barWidth: 10, rightIndex: 500).visibleRange(300, 100),
      (99, 99),
    );
    expect(v.visibleRange(300, 0), (0, -1));
  });
}
