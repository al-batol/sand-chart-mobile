import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'package:sandchart_mobile/core/theme/theme_context.dart';
import 'package:sandchart_mobile/core/theme/tokens.dart';
import 'package:sandchart_mobile/features/replay/presentation/bloc/replay_bloc.dart';
import 'package:sandchart_mobile/l10n/l10n.dart';

/// Picking a start: long-press a bar and start there, start at random, or
/// pick a date.
class StartPickerBar extends StatelessWidget {
  const StartPickerBar({required this.picked, super.key});

  /// Open time of the bar under the crosshair, or `null`.
  final int? picked;

  Future<void> _pickDate(BuildContext context) async {
    final bloc = context.read<ReplayBloc>();
    final now = DateTime.now().toUtc();
    final date = await showDatePicker(
      context: context,
      firstDate: DateTime.utc(2010),
      lastDate: now,
      initialDate: now.subtract(const Duration(days: 30)),
    );
    if (date == null) return;
    final utc = DateTime.utc(date.year, date.month, date.day);
    bloc.add(ReplayStartedNear(utc.millisecondsSinceEpoch));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final starting = context.select<ReplayBloc, bool>(
      (b) => b.state.status == ReplayStatus.starting,
    );
    final at = picked;
    return Material(
      color: context.colors.surfaceContainer,
      child: Padding(
        padding: const EdgeInsets.all(Spacing.sm),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.replayPickHint,
              style: context.text.bodySmall,
              textAlign: TextAlign.center,
            ),
            Gap.sm,
            Wrap(
              alignment: WrapAlignment.center,
              spacing: Spacing.sm,
              runSpacing: Spacing.xs,
              children: [
                FilledButton.icon(
                  key: const ValueKey('replay-start-here'),
                  icon: const Icon(Icons.play_arrow),
                  label: Text(l10n.replayStartHere),
                  onPressed: at == null || starting
                      ? null
                      : () => context.read<ReplayBloc>().add(
                          ReplayStartedAtBar(at),
                        ),
                ),
                OutlinedButton.icon(
                  key: const ValueKey('replay-random'),
                  icon: const Icon(Icons.shuffle),
                  label: Text(l10n.replayRandomStart),
                  onPressed: starting
                      ? null
                      : () => context.read<ReplayBloc>().add(
                          const ReplayStartedAtRandom(),
                        ),
                ),
                OutlinedButton.icon(
                  key: const ValueKey('replay-date'),
                  icon: const Icon(Icons.calendar_month_outlined),
                  label: Text(l10n.replayPickDate),
                  onPressed: starting ? null : () => _pickDate(context),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
