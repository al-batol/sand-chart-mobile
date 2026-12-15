/// Design tokens: the only place where raw sizes live.
///
/// Features never write a literal padding, radius, font size or icon size. They
/// use these tokens (or `context.spacing` / `context.sizes` via
/// `core/theme/theme_context.dart`) so the whole app scales and stays
/// consistent. Values follow a 4 pt grid, like Sandchart desktop.
library;

import 'package:flutter/widgets.dart';

/// Spacing on a 4 pt grid. Use for padding, gaps and margins.
abstract final class Spacing {
  static const double none = 0;
  static const double xxs = 2;
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
  static const double xxxl = 48;
}

/// Vertical and horizontal gaps as widgets, for `Column` / `Row` children.
abstract final class Gap {
  static const SizedBox xs = SizedBox(width: Spacing.xs, height: Spacing.xs);
  static const SizedBox sm = SizedBox(width: Spacing.sm, height: Spacing.sm);
  static const SizedBox md = SizedBox(width: Spacing.md, height: Spacing.md);
  static const SizedBox lg = SizedBox(width: Spacing.lg, height: Spacing.lg);
  static const SizedBox xl = SizedBox(width: Spacing.xl, height: Spacing.xl);
}

/// Corner radii.
abstract final class Radii {
  static const double none = 0;
  static const double sm = 4;
  static const double md = 8;
  static const double lg = 12;
  static const double xl = 16;
  static const double pill = 999;

  static const BorderRadius smAll = BorderRadius.all(Radius.circular(sm));
  static const BorderRadius mdAll = BorderRadius.all(Radius.circular(md));
  static const BorderRadius lgAll = BorderRadius.all(Radius.circular(lg));
  static const BorderRadius xlAll = BorderRadius.all(Radius.circular(xl));
}

/// Component sizes. Touch targets never go below [minTouchTarget] (48 dp,
/// Material and Apple HIG guidance).
abstract final class Sizes {
  static const double minTouchTarget = 48;
  static const double iconSm = 16;
  static const double iconMd = 20;
  static const double iconLg = 24;
  static const double iconXl = 32;
  static const double appBarHeight = 56;
  static const double bottomBarHeight = 64;
  static const double railWidth = 80;
  static const double railExtendedWidth = 220;
  static const double toolbarHeight = 44;
  static const double dividerThickness = 1;
  static const double hairline = 0.5;

  /// Chart chrome (used by sandchart_chart through `ChartTheme`).
  static const double priceAxisWidth = 64;
  static const double timeAxisHeight = 24;
  static const double drawingHandle = 28;

  /// Max width of readable content (forms, settings) on tablets.
  static const double maxContentWidth = 720;
}

/// Durations for motion. Keep animations short; the chart itself never animates
/// data changes.
abstract final class Motion {
  static const Duration fast = Duration(milliseconds: 120);
  static const Duration normal = Duration(milliseconds: 200);
  static const Duration slow = Duration(milliseconds: 320);
}

/// Opacity steps for disabled, hover and overlay states.
abstract final class Opacities {
  static const double disabled = 0.38;
  static const double hover = 0.08;
  static const double pressed = 0.12;
  static const double overlay = 0.6;
}
