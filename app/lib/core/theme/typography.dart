import 'package:material_ui/material_ui.dart';

/// Type scale. Sizes are logical pixels before the user's text scaling, which
/// the app respects (clamped in `app.dart`). Prices and axis labels use
/// tabular figures so digits do not jump while they update.
abstract final class AppTypography {
  static const String? fontFamily =
      null; // platform default until M8 bundles fonts

  static const List<FontFeature> tabular = [FontFeature.tabularFigures()];

  static TextTheme textTheme(Color onSurface, Color muted) {
    TextStyle s(
      double size,
      FontWeight w, {
      double height = 1.3,
      Color? color,
    }) => TextStyle(
      fontSize: size,
      fontWeight: w,
      height: height,
      color: color ?? onSurface,
    );
    return TextTheme(
      displaySmall: s(32, FontWeight.w600, height: 1.15),
      headlineMedium: s(24, FontWeight.w600, height: 1.2),
      headlineSmall: s(20, FontWeight.w600, height: 1.25),
      titleLarge: s(18, FontWeight.w600),
      titleMedium: s(16, FontWeight.w600),
      titleSmall: s(14, FontWeight.w600),
      bodyLarge: s(16, FontWeight.w400, height: 1.45),
      bodyMedium: s(14, FontWeight.w400, height: 1.45),
      bodySmall: s(12, FontWeight.w400, height: 1.4, color: muted),
      labelLarge: s(14, FontWeight.w500),
      labelMedium: s(12, FontWeight.w500),
      labelSmall: s(11, FontWeight.w500, color: muted),
    );
  }

  /// Numbers that update live (prices, OHLC legend, axis labels).
  static TextStyle numeric(TextStyle base) =>
      base.copyWith(fontFeatures: tabular);
}
