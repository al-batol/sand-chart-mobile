import 'package:material_ui/material_ui.dart';
import 'package:sandchart_chart/sandchart_chart.dart';

import 'package:sandchart_mobile/core/theme/theme_context.dart';
import 'package:sandchart_mobile/core/theme/tokens.dart';
import 'package:sandchart_mobile/features/drawings/presentation/widgets/tool_labels.dart';
import 'package:sandchart_mobile/l10n/l10n.dart';

/// The drawing tools by group, the magnet and hide/show. Picking a tool
/// closes the sheet; the controller changes at once.
class ToolPaletteSheet extends StatelessWidget {
  const ToolPaletteSheet({required this.controller, super.key});

  final DrawingController controller;

  static Future<void> show(BuildContext context, DrawingController c) =>
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        showDragHandle: true,
        useSafeArea: true,
        builder: (_) => ToolPaletteSheet(controller: c),
      );

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) => ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.only(bottom: Spacing.lg),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Spacing.lg),
            child: Text(l.drawingsTools, style: context.text.titleMedium),
          ),
          for (final g in ToolGroup.values) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(
                Spacing.lg,
                Spacing.md,
                Spacing.lg,
                Spacing.xs,
              ),
              child: Text(
                context.toolGroupName(g),
                style: context.text.labelMedium?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Spacing.md),
              child: Wrap(
                spacing: Spacing.sm,
                runSpacing: Spacing.sm,
                children: [
                  for (final t in toolsOf(g))
                    ChoiceChip(
                      key: ValueKey('tool-${t.id.name}'),
                      avatar: Icon(toolIcon(t.id), size: Sizes.iconSm),
                      label: Text(context.toolName(t.id)),
                      selected: controller.tool == t.id,
                      onSelected: (_) {
                        controller.selectTool(t.id);
                        Navigator.of(context).pop();
                      },
                    ),
                ],
              ),
            ),
          ],
          const Divider(height: Spacing.xl),
          SwitchListTile(
            key: const ValueKey('drawings-magnet'),
            secondary: const Icon(Icons.attractions_outlined),
            title: Text(l.drawingsMagnet),
            value: controller.magnet,
            onChanged: (v) => controller.magnet = v,
          ),
          ListTile(
            leading: Icon(
              controller.hideAll
                  ? Icons.visibility_outlined
                  : Icons.visibility_off_outlined,
            ),
            title: Text(
              controller.hideAll ? l.drawingsShowAll : l.drawingsHideAll,
            ),
            onTap: () => controller.hideAll = !controller.hideAll,
          ),
          if (controller.hiddenCount > 0)
            ListTile(
              leading: const Icon(Icons.restore),
              title: Text(l.drawingsShowHidden(controller.hiddenCount)),
              onTap: controller.showHidden,
            ),
        ],
      ),
    );
  }
}
