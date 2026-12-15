import 'package:material_ui/material_ui.dart';

import 'package:sandchart_mobile/core/theme/palette.dart';

/// Candle colour presets, as on desktop.
enum CandlePreset { monochrome, greenRed, blueOrange }

/// Colours of the chart canvas. Read with `context.chartColors`.
/// sandchart_chart receives these values; it never reads Theme itself.
@immutable
class ChartColors extends ThemeExtension<ChartColors> {
  const ChartColors({
    required this.background,
    required this.grid,
    required this.axisText,
    required this.axisLine,
    required this.crosshair,
    required this.crosshairLabel,
    required this.up,
    required this.down,
    required this.upWick,
    required this.downWick,
    required this.volumeUp,
    required this.volumeDown,
    required this.lastPriceLine,
    required this.selection,
    required this.seriesPalette,
    required this.positionProfit,
    required this.positionRisk,
  });

  factory ChartColors.of(Brightness b, CandlePreset preset) {
    final dark = b == Brightness.dark;
    final (Color up, Color down) = switch (preset) {
      CandlePreset.monochrome =>
        dark
            ? (Palette.ink100, Palette.ink500)
            : (Palette.ink900, Palette.ink300),
      CandlePreset.greenRed => (Palette.green, Palette.red),
      CandlePreset.blueOrange => (Palette.blue, Palette.orange),
    };
    return ChartColors(
      background: dark ? Palette.ink950 : Palette.white,
      grid: dark ? Palette.ink850 : Palette.ink50,
      axisText: dark ? Palette.ink300 : Palette.ink500,
      axisLine: dark ? Palette.ink700 : Palette.ink100,
      crosshair: dark ? Palette.ink400 : Palette.ink500,
      crosshairLabel: dark ? Palette.ink700 : Palette.ink800,
      up: up,
      down: down,
      upWick: up,
      downWick: down,
      volumeUp: up.withValues(alpha: 0.35),
      volumeDown: down.withValues(alpha: 0.35),
      lastPriceLine: dark ? Palette.accent : Palette.accentDark,
      selection: (dark ? Palette.accent : Palette.accentDark).withValues(
        alpha: 0.2,
      ),
      seriesPalette: dark ? Palette.seriesDark : Palette.seriesLight,
      positionProfit: dark
          ? Palette.positionProfitDark
          : Palette.positionProfitLight,
      positionRisk: dark ? Palette.positionRiskDark : Palette.positionRiskLight,
    );
  }

  /// Slots in [seriesPalette]; indicator and drawing colours are stored as a slot.
  static const int seriesSlots = 8;

  final Color background;
  final Color grid;
  final Color axisText;
  final Color axisLine;
  final Color crosshair;
  final Color crosshairLabel;
  final Color up;
  final Color down;
  final Color upWick;
  final Color downWick;
  final Color volumeUp;
  final Color volumeDown;
  final Color lastPriceLine;
  final Color selection;

  /// Eight colours shared by indicator series and drawings, by slot (0..7).
  final List<Color> seriesPalette;

  /// The reward and risk zones of a long/short position drawing.
  final Color positionProfit;
  final Color positionRisk;

  /// The colour of palette [slot]; out-of-range slots wrap.
  Color series(int slot) => seriesPalette[slot % seriesPalette.length];

  @override
  ChartColors copyWith({
    Color? background,
    Color? grid,
    Color? axisText,
    Color? axisLine,
    Color? crosshair,
    Color? crosshairLabel,
    Color? up,
    Color? down,
    Color? upWick,
    Color? downWick,
    Color? volumeUp,
    Color? volumeDown,
    Color? lastPriceLine,
    Color? selection,
    List<Color>? seriesPalette,
    Color? positionProfit,
    Color? positionRisk,
  }) => ChartColors(
    background: background ?? this.background,
    grid: grid ?? this.grid,
    axisText: axisText ?? this.axisText,
    axisLine: axisLine ?? this.axisLine,
    crosshair: crosshair ?? this.crosshair,
    crosshairLabel: crosshairLabel ?? this.crosshairLabel,
    up: up ?? this.up,
    down: down ?? this.down,
    upWick: upWick ?? this.upWick,
    downWick: downWick ?? this.downWick,
    volumeUp: volumeUp ?? this.volumeUp,
    volumeDown: volumeDown ?? this.volumeDown,
    lastPriceLine: lastPriceLine ?? this.lastPriceLine,
    selection: selection ?? this.selection,
    seriesPalette: seriesPalette ?? this.seriesPalette,
    positionProfit: positionProfit ?? this.positionProfit,
    positionRisk: positionRisk ?? this.positionRisk,
  );

  @override
  ChartColors lerp(ChartColors? other, double t) {
    if (other == null) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return ChartColors(
      background: l(background, other.background),
      grid: l(grid, other.grid),
      axisText: l(axisText, other.axisText),
      axisLine: l(axisLine, other.axisLine),
      crosshair: l(crosshair, other.crosshair),
      crosshairLabel: l(crosshairLabel, other.crosshairLabel),
      up: l(up, other.up),
      down: l(down, other.down),
      upWick: l(upWick, other.upWick),
      downWick: l(downWick, other.downWick),
      volumeUp: l(volumeUp, other.volumeUp),
      volumeDown: l(volumeDown, other.volumeDown),
      lastPriceLine: l(lastPriceLine, other.lastPriceLine),
      selection: l(selection, other.selection),
      seriesPalette: [
        for (var i = 0; i < seriesPalette.length; i++)
          l(seriesPalette[i], other.seriesPalette[i]),
      ],
      positionProfit: l(positionProfit, other.positionProfit),
      positionRisk: l(positionRisk, other.positionRisk),
    );
  }
}

/// Semantic trading colours for UI outside the canvas: price change in the
/// watchlist, P&L in replay, alert badges. Read with `context.tradingColors`.
@immutable
class TradingColors extends ThemeExtension<TradingColors> {
  const TradingColors({
    required this.bullish,
    required this.bearish,
    required this.neutral,
    required this.alert,
    required this.live,
    required this.reconnecting,
    required this.offline,
  });

  factory TradingColors.of(Brightness b) => TradingColors(
    bullish: Palette.green,
    bearish: Palette.red,
    neutral: b == Brightness.dark ? Palette.ink300 : Palette.ink500,
    alert: Palette.warning,
    live: Palette.success,
    reconnecting: Palette.warning,
    offline: Palette.error,
  );

  final Color bullish;
  final Color bearish;
  final Color neutral;
  final Color alert;
  final Color live;
  final Color reconnecting;
  final Color offline;

  @override
  TradingColors copyWith({
    Color? bullish,
    Color? bearish,
    Color? neutral,
    Color? alert,
    Color? live,
    Color? reconnecting,
    Color? offline,
  }) => TradingColors(
    bullish: bullish ?? this.bullish,
    bearish: bearish ?? this.bearish,
    neutral: neutral ?? this.neutral,
    alert: alert ?? this.alert,
    live: live ?? this.live,
    reconnecting: reconnecting ?? this.reconnecting,
    offline: offline ?? this.offline,
  );

  @override
  TradingColors lerp(TradingColors? other, double t) {
    if (other == null) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return TradingColors(
      bullish: l(bullish, other.bullish),
      bearish: l(bearish, other.bearish),
      neutral: l(neutral, other.neutral),
      alert: l(alert, other.alert),
      live: l(live, other.live),
      reconnecting: l(reconnecting, other.reconnecting),
      offline: l(offline, other.offline),
    );
  }
}
