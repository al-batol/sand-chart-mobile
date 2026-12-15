import 'package:flutter/widgets.dart';

import 'package:sandchart_mobile/core/layout/breakpoints.dart';
import 'package:sandchart_mobile/core/theme/tokens.dart';

/// Builds a different layout per [WindowSize], from the space the widget gets
/// (LayoutBuilder), so it also works inside a pane or a bottom sheet.
class ResponsiveBuilder extends StatelessWidget {
  const ResponsiveBuilder({
    required this.compact,
    this.medium,
    this.expanded,
    super.key,
  });

  final WidgetBuilder compact;
  final WidgetBuilder? medium;
  final WidgetBuilder? expanded;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final size = WindowSize.fromWidth(constraints.maxWidth);
      final builder = switch (size) {
        WindowSize.compact => compact,
        WindowSize.medium => medium ?? compact,
        WindowSize.expanded => expanded ?? medium ?? compact,
      };
      return builder(context);
    },
  );
}

/// Centers content and caps its width on tablets (settings, forms, lists).
class MaxWidthBox extends StatelessWidget {
  const MaxWidthBox({
    required this.child,
    this.maxWidth = Sizes.maxContentWidth,
    super.key,
  });

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.topCenter,
    child: ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: child,
    ),
  );
}
