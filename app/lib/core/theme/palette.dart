/// Raw colours. Only `core/theme/` may use this file; everything else reads
/// colours from `Theme.of(context).colorScheme` or the theme extensions.
///
/// Sandchart's look is monochrome by default, with green/red and blue/orange
/// candle presets (same as desktop).
library;

import 'package:flutter/painting.dart';

abstract final class Palette {
  // Neutrals (dark to light).
  static const Color ink950 = Color(0xFF0B0B0D);
  static const Color ink900 = Color(0xFF121215);
  static const Color ink850 = Color(0xFF18181C);
  static const Color ink800 = Color(0xFF202026);
  static const Color ink700 = Color(0xFF2C2C33);
  static const Color ink600 = Color(0xFF3D3D46);
  static const Color ink500 = Color(0xFF5C5C66);
  static const Color ink400 = Color(0xFF7D7D88);
  static const Color ink300 = Color(0xFFA3A3AD);
  static const Color ink200 = Color(0xFFC9C9D1);
  static const Color ink100 = Color(0xFFE6E6EB);
  static const Color ink50 = Color(0xFFF4F4F7);
  static const Color white = Color(0xFFFFFFFF);

  // Candle presets.
  static const Color green = Color(0xFF26A69A);
  static const Color red = Color(0xFFEF5350);
  static const Color blue = Color(0xFF2962FF);
  static const Color orange = Color(0xFFFF9800);

  // Signals.
  static const Color accent = Color(0xFF8AB4F8);
  static const Color accentDark = Color(0xFF1A56DB);
  static const Color warning = Color(0xFFF5A524);
  static const Color error = Color(0xFFE5484D);
  static const Color success = Color(0xFF30A46C);

  // Series palette: eight slots shared by indicator lines and drawings, calm,
  // apart from each other and from the candles (upstream `indicatorPalette`).
  static const List<Color> seriesDark = [
    Color(0xFF6E9FD8),
    Color(0xFFD7A85A),
    Color(0xFF4FB0A0),
    Color(0xFFA58BD6),
    Color(0xFFD9829B),
    Color(0xFF94B85E),
    Color(0xFFE08A5C),
    Color(0xFF8FA3B8),
  ];
  static const List<Color> seriesLight = [
    Color(0xFF2F6DB5),
    Color(0xFFB07A1E),
    Color(0xFF1F8A7A),
    Color(0xFF7357B8),
    Color(0xFFB84F6E),
    Color(0xFF5E8A2A),
    Color(0xFFC2602E),
    Color(0xFF5E7085),
  ];

  // Position drawing zones, both grey: profit lighter, risk darker.
  static const Color positionProfitDark = Color(0x29D2D2D6);
  static const Color positionRiskDark = Color(0x4D78787E);
  static const Color positionProfitLight = Color(0x0D111111);
  static const Color positionRiskLight = Color(0x21111111);
}
