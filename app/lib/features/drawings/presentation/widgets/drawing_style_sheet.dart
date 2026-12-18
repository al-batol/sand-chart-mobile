import 'package:material_ui/material_ui.dart';
import 'package:sandchart_chart/sandchart_chart.dart';

import 'package:sandchart_mobile/core/theme/theme_context.dart';
import 'package:sandchart_mobile/core/theme/tokens.dart';
import 'package:sandchart_mobile/l10n/l10n.dart';

/// Colour, width, dash and the options of the drawing [id]'s kind. Every
/// change is stored at once as one undo step; the next drawing takes the
/// same style.
class DrawingStyleSheet extends StatelessWidget {
  const DrawingStyleSheet({
    required this.controller,
    required this.id,
    super.key,
  });

  final DrawingController controller;
  final String id;

  static Future<void> show(
    BuildContext context,
    DrawingController c,
    String id,
  ) => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    useSafeArea: true,
    builder: (_) => DrawingStyleSheet(controller: c, id: id),
  );

  void _body(DrawingBody Function(DrawingBody b) change) =>
      controller.update(id, (d) => d.copyWith(body: change(d.body)));

  void _style(DrawingStyle Function(DrawingStyle s) change) =>
      controller.update(id, (d) => d.copyWith(style: change(d.style)));

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: controller,
    builder: (context, _) {
      final d = controller.byId(id);
      if (d == null) return const SizedBox.shrink();
      final l = context.l10n;
      final tool = toolFor(d.body);
      final palette = context.chartColors.seriesPalette;
      return ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.fromLTRB(
          Spacing.lg,
          0,
          Spacing.lg,
          Spacing.lg,
        ),
        children: [
          Text(l.drawingsStyle, style: context.text.titleMedium),
          Gap.md,
          _Label(l.drawingsColor),
          Wrap(
            spacing: Spacing.xs,
            children: [
              for (var i = 0; i < DrawingStyle.slots; i++)
                _Swatch(
                  key: ValueKey('drawing-color-$i'),
                  color: palette[i % palette.length],
                  selected: d.style.color == i,
                  label: l.drawingsColorSlot(i + 1),
                  onTap: () => _style((s) => s.copyWith(color: i)),
                ),
            ],
          ),
          if (tool.hasWidth) ...[
            Gap.md,
            _Label(l.drawingsWidth),
            SegmentedButton<int>(
              key: const ValueKey('drawing-width'),
              showSelectedIcon: false,
              segments: [
                for (var w = 1; w <= DrawingStyle.maxWidth; w++)
                  ButtonSegment(value: w, label: Text('$w')),
              ],
              selected: {d.style.width},
              onSelectionChanged: (v) =>
                  _style((s) => s.copyWith(width: v.first)),
            ),
          ],
          if (tool.hasDash)
            _Toggle(
              key: const ValueKey('drawing-dash'),
              label: l.drawingsDashed,
              value: d.style.dash,
              onChanged: (v) => _style((s) => s.copyWith(dash: v)),
            ),
          ..._options(context, d.body),
        ],
      );
    },
  );

  List<Widget> _options(BuildContext context, DrawingBody body) {
    final l = context.l10n;
    return switch (body) {
      TrendBody() => [
        _Toggle(
          key: const ValueKey('drawing-extend-left'),
          label: l.drawingsExtendLeft,
          value: body.extendLeft,
          onChanged: (v) => _body((_) => body.copyWith(extendLeft: v)),
        ),
        _Toggle(
          key: const ValueKey('drawing-extend-right'),
          label: l.drawingsExtendRight,
          value: body.extendRight,
          onChanged: (v) => _body((_) => body.copyWith(extendRight: v)),
        ),
        _Toggle(
          key: const ValueKey('drawing-log'),
          label: l.drawingsLogLine,
          value: body.log,
          onChanged: (v) => _body((_) => body.copyWith(log: v)),
        ),
      ],
      ChannelBody() => [
        _Toggle(
          key: const ValueKey('drawing-extend-left'),
          label: l.drawingsExtendLeft,
          value: body.extendLeft,
          onChanged: (v) => _body((_) => body.copyWith(extendLeft: v)),
        ),
        _Toggle(
          key: const ValueKey('drawing-extend-right'),
          label: l.drawingsExtendRight,
          value: body.extendRight,
          onChanged: (v) => _body((_) => body.copyWith(extendRight: v)),
        ),
        _Toggle(
          key: const ValueKey('drawing-mid'),
          label: l.drawingsMiddleLine,
          value: body.mid,
          onChanged: (v) => _body((_) => body.copyWith(mid: v)),
        ),
        _Toggle(
          key: const ValueKey('drawing-log'),
          label: l.drawingsLogLine,
          value: body.log,
          onChanged: (v) => _body((_) => body.copyWith(log: v)),
        ),
      ],
      RectBody() => [
        _Toggle(
          key: const ValueKey('drawing-extend-right'),
          label: l.drawingsExtendRight,
          value: body.extendRight,
          onChanged: (v) => _body((_) => body.copyWith(extendRight: v)),
        ),
      ],
      TextBody() => [
        Gap.md,
        _Label(l.drawingsTextSize),
        SegmentedButton<int>(
          key: const ValueKey('drawing-text-size'),
          showSelectedIcon: false,
          segments: [
            ButtonSegment(value: 0, label: Text(l.drawingsTextSmall)),
            ButtonSegment(value: 1, label: Text(l.drawingsTextMedium)),
            ButtonSegment(value: 2, label: Text(l.drawingsTextLarge)),
          ],
          selected: {body.size},
          onSelectionChanged: (v) => _body((_) => body.copyWith(size: v.first)),
        ),
      ],
      FibBody() => [
        Gap.md,
        _Label(l.drawingsFibLevels),
        Wrap(
          spacing: Spacing.xs,
          runSpacing: Spacing.xs,
          children: [
            for (final level in {...fibLevels, ...body.levels}.toList()..sort())
              FilterChip(
                key: ValueKey('drawing-fib-$level'),
                label: Text(fibLevelLabel(level)),
                selected: body.levels.contains(level),
                // At least one level stays.
                onSelected:
                    body.levels.length == 1 && body.levels.contains(level)
                    ? null
                    : (on) => _body(
                        (_) => body.copyWith(
                          levels: on
                              ? ([...body.levels, level]..sort())
                              : [
                                  for (final x in body.levels)
                                    if (x != level) x,
                                ],
                        ),
                      ),
              ),
          ],
        ),
      ],
      _ => const [],
    };
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: Spacing.xs),
    child: Text(
      text,
      style: context.text.labelMedium?.copyWith(
        color: context.colors.onSurfaceVariant,
      ),
    ),
  );
}

class _Toggle extends StatelessWidget {
  const _Toggle({
    required this.label,
    required this.value,
    required this.onChanged,
    super.key,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => SwitchListTile(
    contentPadding: EdgeInsets.zero,
    title: Text(label),
    value: value,
    onChanged: onChanged,
  );
}

/// A palette colour, a full touch target with a ring when selected.
class _Swatch extends StatelessWidget {
  const _Swatch({
    required this.color,
    required this.selected,
    required this.label,
    required this.onTap,
    super.key,
  });

  final Color color;
  final bool selected;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    label: label,
    child: InkResponse(
      onTap: onTap,
      radius: Sizes.minTouchTarget / 2,
      child: SizedBox.square(
        dimension: Sizes.minTouchTarget,
        child: Center(
          child: Container(
            width: Sizes.iconXl,
            height: Sizes.iconXl,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              border: Border.all(
                color: selected
                    ? context.colors.onSurface
                    : context.colors.outlineVariant,
                width: selected ? Spacing.xxs : Sizes.dividerThickness,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
