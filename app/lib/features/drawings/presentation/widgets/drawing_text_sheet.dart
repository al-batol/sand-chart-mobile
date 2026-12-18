import 'package:material_ui/material_ui.dart';
import 'package:sandchart_chart/sandchart_chart.dart';

import 'package:sandchart_mobile/core/theme/theme_context.dart';
import 'package:sandchart_mobile/core/theme/tokens.dart';
import 'package:sandchart_mobile/l10n/l10n.dart';

/// The editor of a text label or a note; completes with the text, or null
/// when dismissed.
class DrawingTextSheet extends StatefulWidget {
  const DrawingTextSheet({required this.note, this.initial = '', super.key});

  /// A note on a bar (bytes limit) rather than a text label.
  final bool note;
  final String initial;

  static Future<String?> show(
    BuildContext context, {
    required bool note,
    String initial = '',
  }) => showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    useSafeArea: true,
    builder: (_) => DrawingTextSheet(note: note, initial: initial),
  );

  @override
  State<DrawingTextSheet> createState() => _DrawingTextSheetState();
}

class _DrawingTextSheetState extends State<DrawingTextSheet> {
  late final TextEditingController _text = TextEditingController(
    text: widget.initial,
  );

  int get _max => widget.note ? noteMaxBytes : textMaxChars;
  int _count(String t) => widget.note ? noteBytes(t) : t.runes.length;
  String _limit(String t) => widget.note ? clampNoteText(t) : clampLabelText(t);

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Padding(
      padding: EdgeInsets.only(
        left: Spacing.lg,
        right: Spacing.lg,
        bottom: MediaQuery.viewInsetsOf(context).bottom + Spacing.lg,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            widget.note ? l.drawingsNoteTitle : l.drawingsTextTitle,
            style: context.text.titleMedium,
          ),
          Gap.md,
          ValueListenableBuilder(
            valueListenable: _text,
            builder: (context, value, _) => TextField(
              key: const ValueKey('drawing-text-field'),
              controller: _text,
              autofocus: true,
              minLines: 2,
              maxLines: 8,
              decoration: InputDecoration(
                hintText: widget.note ? l.drawingsNoteHint : l.drawingsTextHint,
                counterText: '${_count(value.text)} / $_max',
              ),
              onChanged: (t) {
                final cut = _limit(t);
                if (cut != t) {
                  _text.value = TextEditingValue(
                    text: cut,
                    selection: TextSelection.collapsed(offset: cut.length),
                  );
                }
              },
            ),
          ),
          Gap.md,
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(l.commonCancel),
              ),
              Gap.sm,
              FilledButton(
                key: const ValueKey('drawing-text-save'),
                onPressed: () => Navigator.of(context).pop(_text.text),
                child: Text(l.drawingsSave),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
