import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sandchart_mobile/core/theme/theme_context.dart';
import 'package:sandchart_mobile/core/theme/tokens.dart';
import 'package:sandchart_mobile/features/connection/domain/entities/connection_status.dart';
import 'package:sandchart_mobile/features/connection/presentation/cubit/connection_cubit.dart';

/// A small dot plus label, like the desktop status bar.
class ConnectionIndicator extends StatelessWidget {
  const ConnectionIndicator({super.key});

  @override
  Widget build(
    BuildContext context,
  ) => BlocBuilder<ConnectionCubit, ConnectionStatus>(
    builder: (context, status) {
      final colors = context.tradingColors;
      final (Color color, String label) = switch (status) {
        ConnectionStatus.connecting => (colors.neutral, 'Connecting'),
        ConnectionStatus.live => (colors.live, 'Live'),
        ConnectionStatus.reconnecting => (colors.reconnecting, 'Reconnecting'),
        ConnectionStatus.offline => (colors.offline, 'Offline'),
      };
      return Semantics(
        label: 'Connection: $label',
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              child: const SizedBox.square(dimension: Spacing.sm),
            ),
            Gap.xs,
            Text(label, style: context.text.labelSmall),
          ],
        ),
      );
    },
  );
}
