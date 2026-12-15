import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sandchart_mobile/core/layout/responsive_builder.dart';
import 'package:sandchart_mobile/core/router/routes.dart';
import 'package:sandchart_mobile/core/theme/chart_theme.dart';
import 'package:sandchart_mobile/core/theme/theme_context.dart';
import 'package:sandchart_mobile/core/theme/tokens.dart';
import 'package:sandchart_mobile/features/settings/domain/entities/app_settings.dart';
import 'package:sandchart_mobile/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:sandchart_mobile/features/settings/presentation/theme_mapping.dart';
import 'package:sandchart_mobile/l10n/l10n.dart';

/// Reads the app-wide [SettingsCubit] provided above the router.
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: BlocConsumer<SettingsCubit, SettingsState>(
        listenWhen: (a, b) => b.failure != null && a.failure != b.failure,
        listener: (context, state) => ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(l10n.settingsSaveFailed))),
        builder: (context, state) {
          final s = state.settings;
          final cubit = context.read<SettingsCubit>();
          return MaxWidthBox(
            child: ListView(
              children: [
                _Header(l10n.settingsAppearance),
                _ChoiceRow<ThemeChoice>(
                  key: const Key('settings.theme'),
                  title: l10n.settingsTheme,
                  values: ThemeChoice.values,
                  selected: s.theme,
                  label: (v) => switch (v) {
                    ThemeChoice.dark => l10n.settingsThemeDark,
                    ThemeChoice.light => l10n.settingsThemeLight,
                  },
                  onSelected: (v) => cubit.set(SettingUpdate.theme(v)),
                ),
                _ChoiceRow<CandleColors>(
                  key: const Key('settings.candles'),
                  title: l10n.settingsCandles,
                  values: CandleColors.values,
                  selected: s.candles,
                  label: (v) => switch (v) {
                    CandleColors.mono => l10n.settingsCandlesMono,
                    CandleColors.classic => l10n.settingsCandlesClassic,
                    CandleColors.safe => l10n.settingsCandlesSafe,
                  },
                  avatar: (v) => _CandleSwatch(v.preset),
                  onSelected: (v) => cubit.set(SettingUpdate.candles(v)),
                ),
                _ChoiceRow<LanguageChoice>(
                  key: const Key('settings.language'),
                  title: l10n.settingsLanguage,
                  values: LanguageChoice.values,
                  selected: s.language,
                  // Language names are written in their own language.
                  label: (v) => switch (v) {
                    LanguageChoice.auto => l10n.settingsLanguageAuto,
                    LanguageChoice.en => 'English',
                    LanguageChoice.ru => 'Русский',
                  },
                  onSelected: (v) => cubit.set(SettingUpdate.language(v)),
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.extension_outlined),
                  title: Text(l10n.settingsModules),
                  subtitle: Text(l10n.settingsModulesHint),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.go(AppRoutes.settingsModules),
                ),
                ListTile(
                  leading: const Icon(Icons.info_outline),
                  title: Text(l10n.settingsAbout),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.go(AppRoutes.settingsAbout),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(
      Spacing.lg,
      Spacing.lg,
      Spacing.lg,
      Spacing.xs,
    ),
    child: Text(
      text,
      style: context.text.labelLarge?.copyWith(
        color: context.colors.onSurfaceVariant,
      ),
    ),
  );
}

/// A titled row of chips; wraps at large text sizes instead of overflowing.
class _ChoiceRow<T> extends StatelessWidget {
  const _ChoiceRow({
    required this.title,
    required this.values,
    required this.selected,
    required this.label,
    required this.onSelected,
    this.avatar,
    super.key,
  });

  final String title;
  final List<T> values;
  final T selected;
  final String Function(T) label;
  final Widget Function(T)? avatar;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(
      horizontal: Spacing.lg,
      vertical: Spacing.sm,
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: context.text.titleMedium),
        Gap.sm,
        Wrap(
          spacing: Spacing.sm,
          runSpacing: Spacing.sm,
          children: [
            for (final v in values)
              ChoiceChip(
                label: Text(label(v)),
                avatar: avatar?.call(v),
                selected: v == selected,
                onSelected: (_) {
                  if (v != selected) onSelected(v);
                },
              ),
          ],
        ),
      ],
    ),
  );
}

/// The up and down colours of a candle preset in the current brightness.
class _CandleSwatch extends StatelessWidget {
  const _CandleSwatch(this.preset);
  final CandlePreset preset;

  @override
  Widget build(BuildContext context) {
    final c = ChartColors.of(context.theme.brightness, preset);
    return FittedBox(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.square_rounded, size: Sizes.iconSm, color: c.up),
          Icon(Icons.square_rounded, size: Sizes.iconSm, color: c.down),
        ],
      ),
    );
  }
}
