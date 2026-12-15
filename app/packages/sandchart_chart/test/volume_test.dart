import 'package:flutter_test/flutter_test.dart';
import 'package:sandchart_chart/src/engine/volume.dart';

// Ported from upstream app/ui/src/chart/volume.test.ts.
void main() {
  test('overlay volume is 90 px, and a quarter of a low price plot', () {
    expect(overlayVolumeHeight(700), 90);
    expect(overlayVolumeHeight(360), 90);
    expect(overlayVolumeHeight(240), 60);
    expect(overlayVolumeHeight(0), 0);
  });

  test('volume pane is a fifth of the plot within 48..120 px', () {
    expect(volumePaneHeight(500), 100);
    expect(volumePaneHeight(100), 48);
    expect(volumePaneHeight(1000), 120);
  });

  test('labels volumes compactly', () {
    expect(formatVolume(950, 0), '950');
    expect(formatVolume(1234, 2), '12.3');
    expect(formatVolume(1234, 3), '1.23');
    expect(formatVolume(12500, 0), '12.5K');
    expect(formatVolume(3456789, 0), '3.46M');
    expect(formatVolume(123400000, 0), '123M');
    expect(formatVolume(1200000000, 0), '1.2B');
    expect(formatVolume(0, 3), '0');
  });
}
