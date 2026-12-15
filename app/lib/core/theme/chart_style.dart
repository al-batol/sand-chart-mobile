import 'package:material_ui/material_ui.dart';
import 'package:sandchart_chart/sandchart_chart.dart';

import 'package:sandchart_mobile/core/theme/theme_context.dart';
import 'package:sandchart_mobile/core/theme/tokens.dart';
import 'package:sandchart_mobile/core/theme/typography.dart';

/// Builds the [ChartStyle] that sandchart_chart paints with, from the theme
/// and the design tokens. The chart package never reads Theme itself.
extension ChartStyleContext on BuildContext {
  ChartStyle get chartStyle {
    final c = chartColors;
    return ChartStyle(
      background: c.background,
      grid: c.grid,
      axisText: c.axisText,
      axisLine: c.axisLine,
      crosshair: c.crosshair,
      up: c.up,
      down: c.down,
      volumeUp: c.volumeUp,
      volumeDown: c.volumeDown,
      lastPriceLine: c.lastPriceLine,
      axisTextStyle: AppTypography.numeric(
        text.labelSmall!.copyWith(color: c.axisText),
      ),
      priceAxisWidth: Sizes.priceAxisWidth,
      timeAxisHeight: Sizes.timeAxisHeight,
      handleSize: Sizes.drawingHandle,
    );
  }
}
