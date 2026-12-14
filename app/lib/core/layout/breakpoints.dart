import 'package:flutter/widgets.dart';

import 'package:sandchart_mobile/core/theme/tokens.dart';

/// Window size classes (Material 3 guidance), by the width the app has, not the
/// device type. A phone in landscape or an iPad in split view gets the class
/// that fits its width.
enum WindowSize {
  /// < 600 dp: phones in portrait. Bottom navigation, one pane.
  compact,

  /// 600–839 dp: large phones in landscape, small tablets, split view.
  /// Navigation rail, one pane with wider margins.
  medium,

  /// >= 840 dp: tablets and foldables. Navigation rail (extended from 1200),
  /// two panes where a feature offers them (for example chart + watchlist).
  expanded;

  static const double mediumMin = 600;
  static const double expandedMin = 840;
  static const double largeMin = 1200;

  static WindowSize fromWidth(double width) {
    if (width >= expandedMin) return WindowSize.expanded;
    if (width >= mediumMin) return WindowSize.medium;
    return WindowSize.compact;
  }

  bool get isCompact => this == WindowSize.compact;
  bool get isMedium => this == WindowSize.medium;
  bool get isExpanded => this == WindowSize.expanded;
  bool get atLeastMedium => this != WindowSize.compact;
}

/// Responsive helpers on [BuildContext]. They read only the size from
/// MediaQuery, so widgets rebuild on rotation and resize, not on every
/// MediaQuery change.
extension ResponsiveContext on BuildContext {
  Size get screenSize => MediaQuery.sizeOf(this);
  WindowSize get windowSize =>
      WindowSize.fromWidth(MediaQuery.sizeOf(this).width);
  bool get isLandscape =>
      MediaQuery.orientationOf(this) == Orientation.landscape;

  /// Horizontal page margin for the current window size.
  double get pageMargin => switch (windowSize) {
    WindowSize.compact => Spacing.lg,
    WindowSize.medium => Spacing.xl,
    WindowSize.expanded => Spacing.xxl,
  };

  /// Picks a value per window size; [medium] and [expanded] fall back to the
  /// next smaller one.
  T responsive<T>({required T compact, T? medium, T? expanded}) =>
      switch (windowSize) {
        WindowSize.compact => compact,
        WindowSize.medium => medium ?? compact,
        WindowSize.expanded => expanded ?? medium ?? compact,
      };
}
