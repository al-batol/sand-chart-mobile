import 'package:material_ui/material_ui.dart';

import 'package:sandchart_mobile/core/theme/theme_context.dart';
import 'package:sandchart_mobile/core/theme/tokens.dart';
import 'package:sandchart_mobile/l10n/l10n.dart';

/// Shared loading / error / empty / placeholder views, so every screen shows
/// these states the same way (plan: every state has a loading and error view).
class LoadingView extends StatelessWidget {
  const LoadingView({super.key});

  @override
  Widget build(BuildContext context) =>
      const Center(child: CircularProgressIndicator.adaptive());
}

class MessageView extends StatelessWidget {
  const MessageView({
    required this.icon,
    required this.title,
    this.message,
    this.action,
    super.key,
  });

  final IconData icon;
  final String title;
  final String? message;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(Spacing.xl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: Sizes.iconXl,
            color: context.colors.onSurfaceVariant,
          ),
          Gap.md,
          Text(
            title,
            style: context.text.titleMedium,
            textAlign: TextAlign.center,
          ),
          if (message != null) ...[
            Gap.sm,
            Text(
              message!,
              style: context.text.bodySmall,
              textAlign: TextAlign.center,
            ),
          ],
          if (action != null) ...[Gap.lg, action!],
        ],
      ),
    ),
  );
}

class ErrorView extends StatelessWidget {
  const ErrorView({required this.message, this.onRetry, super.key});

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) => MessageView(
    icon: Icons.error_outline,
    title: context.l10n.commonErrorTitle,
    message: message,
    action: onRetry == null
        ? null
        : OutlinedButton(
            onPressed: onRetry,
            child: Text(context.l10n.commonRetry),
          ),
  );
}

/// Marks a screen that a later milestone builds.
class ComingSoonView extends StatelessWidget {
  const ComingSoonView({
    required this.title,
    required this.milestone,
    super.key,
  });

  final String title;
  final String milestone;

  @override
  Widget build(BuildContext context) => MessageView(
    icon: Icons.construction_outlined,
    title: title,
    message: context.l10n.commonComingSoon(milestone),
  );
}
