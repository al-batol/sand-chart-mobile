import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sandchart_mobile/core/di/injection.dart';
import 'package:sandchart_mobile/core/layout/responsive_builder.dart';
import 'package:sandchart_mobile/core/theme/theme_context.dart';
import 'package:sandchart_mobile/core/theme/tokens.dart';
import 'package:sandchart_mobile/core/widgets/status_views.dart';
import 'package:sandchart_mobile/features/settings/domain/entities/engine_module.dart';
import 'package:sandchart_mobile/features/settings/presentation/cubit/modules_cubit.dart';
import 'package:sandchart_mobile/l10n/l10n.dart';

class ModulesPage extends StatelessWidget {
  const ModulesPage({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => getIt<ModulesCubit>()..load().ignore(),
    child: const ModulesView(),
  );
}

/// Split from [ModulesPage] so widget tests can pump it with a mocked cubit.
class ModulesView extends StatelessWidget {
  const ModulesView({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsModules)),
      body: BlocConsumer<ModulesCubit, ModulesState>(
        listenWhen: (a, b) => b.notice != null && a.notice != b.notice,
        listener: (context, state) {
          final text = switch (state.notice!) {
            DataCleared(:final candles) => l10n.modulesCleared(candles),
            ActionFailed() => l10n.modulesActionFailed,
          };
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(text)));
        },
        builder: (context, state) => switch (state.status) {
          ModulesStatus.initial || ModulesStatus.loading => const LoadingView(),
          ModulesStatus.failure when state.modules.isEmpty => ErrorView(
            message: state.failure?.message ?? '',
            onRetry: () => context.read<ModulesCubit>().load(),
          ),
          _ => MaxWidthBox(
            child: ListView(
              children: [
                Padding(
                  padding: const EdgeInsets.all(Spacing.lg),
                  child: Text(
                    l10n.modulesIntro,
                    style: context.text.bodyMedium?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ),
                for (final m in state.modules)
                  _ModuleCard(module: m, busy: state.busy == m.id),
              ],
            ),
          ),
        },
      ),
    );
  }
}

class _ModuleCard extends StatelessWidget {
  const _ModuleCard({required this.module, required this.busy});

  final EngineModule module;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cubit = context.read<ModulesCubit>();
    return Card(
      key: Key('module.${module.id}'),
      margin: const EdgeInsets.symmetric(
        horizontal: Spacing.lg,
        vertical: Spacing.sm,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: Spacing.sm),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SwitchListTile(
              title: Text(moduleName(l10n, module.id)),
              subtitle: Text(
                module.canToggle
                    ? l10n.modulesCachedCandles(module.cachedCandles)
                    : l10n.modulesAlwaysOn,
              ),
              value: module.enabled,
              onChanged: module.canToggle && !busy
                  ? (on) => cubit.setEnabled(module.id, enabled: on)
                  : null,
            ),
            for (final h in module.hosts)
              ListTile(
                dense: true,
                leading: const Icon(Icons.dns_outlined, size: Sizes.iconMd),
                title: Text(h.address, style: context.text.bodyMedium),
                subtitle: Text(
                  '${hostPurpose(l10n, h.purpose)} · ${hostRole(l10n, h.role)}',
                ),
              ),
            if (module.sources.isNotEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: Spacing.lg),
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: TextButton.icon(
                    icon: const Icon(Icons.delete_outline),
                    label: Text(l10n.modulesClearData),
                    onPressed: module.canClear && !busy
                        ? () => _confirmClear(context, cubit)
                        : null,
                  ),
                ),
              ),
            if (module.sources.isNotEmpty && module.enabled)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: Spacing.lg),
                child: Text(
                  l10n.modulesClearNeedsOff,
                  style: context.text.bodySmall,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmClear(BuildContext context, ModulesCubit cubit) async {
    final l10n = context.l10n;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.modulesClearTitle(moduleName(l10n, module.id))),
        content: Text(l10n.modulesClearBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l10n.modulesClearData),
          ),
        ],
      ),
    );
    if (ok ?? false) await cubit.clearData(module.id);
  }
}

String moduleName(AppLocalizations l10n, String id) => switch (id) {
  'binance' => l10n.moduleBinance,
  'updates' => l10n.moduleUpdates,
  _ => id,
};

String hostPurpose(AppLocalizations l10n, String purpose) => switch (purpose) {
  'market_data' => l10n.hostPurposeMarketData,
  'live_candles' => l10n.hostPurposeLiveCandles,
  'update_check' => l10n.hostPurposeUpdateCheck,
  'update_file' => l10n.hostPurposeUpdateFile,
  _ => purpose,
};

String hostRole(AppLocalizations l10n, HostRole role) => switch (role) {
  HostRole.primary => l10n.hostRolePrimary,
  HostRole.fallback => l10n.hostRoleFallback,
  HostRole.onDemand => l10n.hostRoleOnDemand,
};
