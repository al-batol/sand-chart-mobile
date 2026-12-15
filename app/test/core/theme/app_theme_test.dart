import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:sandchart_mobile/core/theme/app_theme.dart';
import 'package:sandchart_mobile/core/theme/chart_theme.dart';
import 'package:sandchart_mobile/core/theme/tokens.dart';

void main() {
  for (final theme in [AppTheme.light(), AppTheme.dark()]) {
    group('${theme.brightness.name} theme', () {
      test('carries the chart and trading extensions', () {
        expect(theme.extension<ChartColors>(), isNotNull);
        expect(theme.extension<TradingColors>(), isNotNull);
      });

      test('buttons keep the minimum touch target', () {
        final size = theme.filledButtonTheme.style!.minimumSize!.resolve({});
        expect(size!.height, greaterThanOrEqualTo(Sizes.minTouchTarget));
      });
    });
  }

  test('candle presets change only candle colours', () {
    final mono = ChartColors.of(Brightness.dark, CandlePreset.monochrome);
    final gr = ChartColors.of(Brightness.dark, CandlePreset.greenRed);
    expect(gr.up, isNot(mono.up));
    expect(gr.background, mono.background);
  });

  test('ChartColors lerp at 0 and 1 returns the ends', () {
    final a = ChartColors.of(Brightness.dark, CandlePreset.monochrome);
    final b = ChartColors.of(Brightness.light, CandlePreset.monochrome);
    expect(a.lerp(b, 0).background, a.background);
    expect(a.lerp(b, 1).background, b.background);
  });

  test('series palette has eight distinct slots in both themes', () {
    for (final b in Brightness.values) {
      final c = ChartColors.of(b, CandlePreset.monochrome);
      expect(c.seriesPalette, hasLength(ChartColors.seriesSlots));
      expect(c.seriesPalette.toSet(), hasLength(ChartColors.seriesSlots));
      expect(c.series(9), c.seriesPalette[1]);
    }
  });

  test('ChartColors lerp blends the series palette slot by slot', () {
    final a = ChartColors.of(Brightness.dark, CandlePreset.monochrome);
    final b = ChartColors.of(Brightness.light, CandlePreset.monochrome);
    expect(a.lerp(b, 1).seriesPalette, b.seriesPalette);
    expect(a.lerp(b, 0).positionRisk, a.positionRisk);
  });
}
