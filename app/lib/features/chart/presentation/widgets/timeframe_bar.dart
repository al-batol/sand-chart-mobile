import 'package:material_ui/material_ui.dart';

import 'package:sandchart_mobile/core/theme/tokens.dart';
import 'package:sandchart_mobile/features/chart/domain/entities/timeframe.dart';
import 'package:sandchart_mobile/l10n/l10n.dart';

/// Every timeframe as a chip in one scrollable row; the selected one is
/// scrolled into view.
class TimeframeBar extends StatelessWidget {
  const TimeframeBar({
    required this.selected,
    required this.onSelected,
    this.enabled,
    super.key,
  });

  final Timeframe selected;
  final ValueChanged<Timeframe> onSelected;

  /// Which timeframes can be picked; `null` means all (a replay offers only
  /// those built from its step timeframe).
  final bool Function(Timeframe)? enabled;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    label: context.l10n.chartTimeframe,
    child: SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(
        horizontal: Spacing.sm,
        vertical: Spacing.xs,
      ),
      child: Row(
        children: [
          for (final tf in Timeframe.values)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Spacing.xxs),
              child: ChoiceChip(
                key: ValueKey('tf-${tf.code}'),
                label: Text(tf.code),
                selected: tf == selected,
                onSelected: enabled?.call(tf) ?? true
                    ? (_) {
                        if (tf != selected) onSelected(tf);
                      }
                    : null,
              ),
            ),
        ],
      ),
    ),
  );
}
