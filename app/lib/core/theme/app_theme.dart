import 'package:material_ui/material_ui.dart';

import 'package:sandchart_mobile/core/theme/chart_theme.dart';
import 'package:sandchart_mobile/core/theme/palette.dart';
import 'package:sandchart_mobile/core/theme/tokens.dart';
import 'package:sandchart_mobile/core/theme/typography.dart';

/// Builds the light and dark [ThemeData]. Every component theme is set here
/// from the tokens, so features use plain Material widgets and get the
/// Sandchart look without styling them.
abstract final class AppTheme {
  static ThemeData light({CandlePreset preset = CandlePreset.monochrome}) =>
      _build(Brightness.light, preset);

  static ThemeData dark({CandlePreset preset = CandlePreset.monochrome}) =>
      _build(Brightness.dark, preset);

  static ThemeData _build(Brightness b, CandlePreset preset) {
    final dark = b == Brightness.dark;
    final scheme = ColorScheme(
      brightness: b,
      primary: dark ? Palette.ink50 : Palette.ink900,
      onPrimary: dark ? Palette.ink950 : Palette.white,
      secondary: dark ? Palette.accent : Palette.accentDark,
      onSecondary: dark ? Palette.ink950 : Palette.white,
      error: Palette.error,
      onError: Palette.white,
      surface: dark ? Palette.ink950 : Palette.white,
      onSurface: dark ? Palette.ink50 : Palette.ink900,
      onSurfaceVariant: dark ? Palette.ink300 : Palette.ink500,
      surfaceContainerLowest: dark ? Palette.ink950 : Palette.white,
      surfaceContainerLow: dark ? Palette.ink900 : Palette.ink50,
      surfaceContainer: dark ? Palette.ink850 : Palette.ink50,
      surfaceContainerHigh: dark ? Palette.ink800 : Palette.ink100,
      surfaceContainerHighest: dark ? Palette.ink700 : Palette.ink200,
      outline: dark ? Palette.ink600 : Palette.ink200,
      outlineVariant: dark ? Palette.ink800 : Palette.ink100,
    );
    final text = AppTypography.textTheme(
      scheme.onSurface,
      scheme.onSurfaceVariant,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: b,
      colorScheme: scheme,
      textTheme: text,
      scaffoldBackgroundColor: scheme.surface,
      visualDensity: VisualDensity.standard,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      splashFactory: InkSparkle.splashFactory,
      extensions: [ChartColors.of(b, preset), TradingColors.of(b)],
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        toolbarHeight: Sizes.appBarHeight,
        titleTextStyle: text.titleLarge,
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: Sizes.bottomBarHeight,
        backgroundColor: scheme.surfaceContainerLow,
        indicatorColor: scheme.surfaceContainerHighest,
        labelTextStyle: WidgetStatePropertyAll(text.labelMedium),
        iconTheme: WidgetStatePropertyAll(
          IconThemeData(size: Sizes.iconLg, color: scheme.onSurface),
        ),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: scheme.surfaceContainerLow,
        indicatorColor: scheme.surfaceContainerHighest,
        minWidth: Sizes.railWidth,
        minExtendedWidth: Sizes.railExtendedWidth,
        selectedLabelTextStyle: text.labelMedium,
        unselectedLabelTextStyle: text.labelMedium?.copyWith(
          color: scheme.onSurfaceVariant,
        ),
      ),
      cardTheme: CardThemeData(
        color: scheme.surfaceContainerLow,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: Radii.lgAll,
          side: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant,
        thickness: Sizes.dividerThickness,
        space: Sizes.dividerThickness,
      ),
      listTileTheme: ListTileThemeData(
        contentPadding: const EdgeInsets.symmetric(horizontal: Spacing.lg),
        minTileHeight: Sizes.minTouchTarget,
        iconColor: scheme.onSurfaceVariant,
        titleTextStyle: text.bodyLarge,
        subtitleTextStyle: text.bodySmall,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainer,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: Spacing.lg,
          vertical: Spacing.md,
        ),
        border: OutlineInputBorder(
          borderRadius: Radii.mdAll,
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: Radii.mdAll,
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: Radii.mdAll,
          borderSide: BorderSide(color: scheme.secondary),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(Sizes.minTouchTarget, Sizes.minTouchTarget),
          padding: const EdgeInsets.symmetric(horizontal: Spacing.xl),
          shape: const RoundedRectangleBorder(borderRadius: Radii.mdAll),
          textStyle: text.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(Sizes.minTouchTarget, Sizes.minTouchTarget),
          padding: const EdgeInsets.symmetric(horizontal: Spacing.xl),
          shape: const RoundedRectangleBorder(borderRadius: Radii.mdAll),
          side: BorderSide(color: scheme.outline),
          textStyle: text.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(Sizes.minTouchTarget, Sizes.minTouchTarget),
          shape: const RoundedRectangleBorder(borderRadius: Radii.mdAll),
          textStyle: text.labelLarge,
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          minimumSize: const Size(Sizes.minTouchTarget, Sizes.minTouchTarget),
          iconSize: Sizes.iconLg,
        ),
      ),
      chipTheme: ChipThemeData(
        shape: const RoundedRectangleBorder(borderRadius: Radii.smAll),
        labelStyle: text.labelMedium,
        padding: const EdgeInsets.symmetric(horizontal: Spacing.sm),
        side: BorderSide(color: scheme.outlineVariant),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: scheme.surfaceContainerLow,
        showDragHandle: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(Radii.xl)),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surfaceContainerLow,
        shape: const RoundedRectangleBorder(borderRadius: Radii.xlAll),
        titleTextStyle: text.titleLarge,
        contentTextStyle: text.bodyMedium,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: scheme.surfaceContainerHighest,
        contentTextStyle: text.bodyMedium,
        shape: const RoundedRectangleBorder(borderRadius: Radii.mdAll),
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: scheme.surfaceContainerHighest,
          borderRadius: Radii.smAll,
        ),
        textStyle: text.labelMedium,
      ),
    );
  }
}
