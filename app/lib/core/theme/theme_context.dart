import 'package:material_ui/material_ui.dart';

import 'package:sandchart_mobile/core/theme/chart_theme.dart';

/// Short, typed access to the theme from any widget:
/// `context.colors.primary`, `context.text.bodyMedium`,
/// `context.chartColors.up`, `context.tradingColors.bullish`.
extension ThemeContext on BuildContext {
  ThemeData get theme => Theme.of(this);
  ColorScheme get colors => Theme.of(this).colorScheme;
  TextTheme get text => Theme.of(this).textTheme;
  ChartColors get chartColors => Theme.of(this).extension<ChartColors>()!;
  TradingColors get tradingColors => Theme.of(this).extension<TradingColors>()!;
}
