import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart' show Left, Right;
import 'package:material_ui/material_ui.dart';

import 'package:sandchart_mobile/core/error/failures.dart';
import 'package:sandchart_mobile/core/layout/responsive_builder.dart';
import 'package:sandchart_mobile/core/theme/theme_context.dart';
import 'package:sandchart_mobile/core/theme/tokens.dart';
import 'package:sandchart_mobile/features/indicators/domain/entities/chart_indicator.dart';
import 'package:sandchart_mobile/features/indicators/domain/entities/indicator.dart';
import 'package:sandchart_mobile/features/indicators/domain/entities/indicator_param.dart';
import 'package:sandchart_mobile/features/indicators/domain/usecases/chart_indicator_usecases.dart';
import 'package:sandchart_mobile/features/indicators/presentation/cubit/indicators_cubit.dart';
import 'package:sandchart_mobile/features/indicators/presentation/widgets/indicator_plots.dart';
import 'package:sandchart_mobile/l10n/l10n.dart';

void _snack(BuildContext context, String text) =>
    ScaffoldMessenger.maybeOf(context)
      ?..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));

String _failureText(BuildContext context, Failure f) => switch (f) {
  InvalidInputFailure(:final message) => context.l10n.indicatorsNotValid(
    message,
  ),
  _ => context.l10n.indicatorsSaveFailed,
};

/// The chart's indicators (show/hide, settings, remove), everything that can
/// be added, modules that failed to load, and "Install from file".
class IndicatorsSheet extends StatelessWidget {
  const IndicatorsSheet({super.key});

  /// Opens the sheet with the [IndicatorsCubit] above [context].
  static Future<void> show(BuildContext context) {
    final cubit = context.read<IndicatorsCubit>();
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) =>
          BlocProvider.value(value: cubit, child: const IndicatorsSheet()),
    );
  }

  @override
  Widget build(BuildContext context) => DraggableScrollableSheet(
    expand: false,
    initialChildSize: 0.7,
    minChildSize: 0.4,
    maxChildSize: 1,
    builder: (context, scroll) => BlocBuilder<IndicatorsCubit, IndicatorsState>(
      builder: (context, state) {
        final l10n = context.l10n;
        return MaxWidthBox(
          child: ListView(
            controller: scroll,
            padding: const EdgeInsets.only(bottom: Spacing.xl),
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: Spacing.lg),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.indicatorsTitle,
                        style: context.text.titleLarge,
                      ),
                    ),
                    TextButton.icon(
                      key: const ValueKey('indicators-install'),
                      icon: const Icon(Icons.file_open_outlined),
                      label: Text(l10n.indicatorsInstallFromFile),
                      onPressed: () => _installFromFile(context),
                    ),
                  ],
                ),
              ),
              if (state.status == IndicatorsStatus.failure)
                ListTile(
                  leading: Icon(
                    Icons.error_outline,
                    color: context.colors.error,
                  ),
                  title: Text(l10n.indicatorsLoadFailed),
                  trailing: TextButton(
                    onPressed: () => context.read<IndicatorsCubit>().load(),
                    child: Text(l10n.commonRetry),
                  ),
                ),
              _Header(l10n.indicatorsOnChart),
              if (state.items.isEmpty)
                ListTile(
                  title: Text(
                    l10n.indicatorsNone,
                    style: context.text.bodyMedium?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ),
              for (final item in state.items)
                _ItemTile(item: item, state: state),
              _Header(l10n.indicatorsAvailable),
              for (final d in state.catalog.indicators)
                _DefinitionTile(definition: d),
              if (state.catalog.failed.isNotEmpty ||
                  state.catalog.error != null)
                _Header(l10n.indicatorsFailedToLoad),
              if (state.catalog.error case final error?)
                ListTile(
                  leading: Icon(
                    Icons.error_outline,
                    color: context.colors.error,
                  ),
                  title: Text(error),
                ),
              for (final f in state.catalog.failed)
                ListTile(
                  leading: Icon(
                    Icons.warning_amber,
                    color: context.colors.error,
                  ),
                  title: Text(f.id),
                  subtitle: Text(f.error),
                ),
            ],
          ),
        );
      },
    ),
  );

  static Future<void> _installFromFile(BuildContext context) async {
    final cubit = context.read<IndicatorsCubit>();
    final l10n = context.l10n;
    final picked = await cubit.pickFile();
    if (!context.mounted) return;
    switch (picked) {
      case Left(value: final f):
        _snack(
          context,
          f is InvalidInputFailure
              ? l10n.indicatorsNotValid(f.message)
              : l10n.indicatorsFileError,
        );
      case Right(value: null):
        return;
      case Right(value: (final file, final inspection)?):
        final ok = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            icon: const Icon(Icons.extension_outlined),
            title: Text(l10n.indicatorsInstallTitle(inspection.meta.name)),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (inspection.meta.description.isNotEmpty) ...[
                    Text(inspection.meta.description),
                    Gap.sm,
                  ],
                  Text(l10n.indicatorsInstallBody(inspection.meta.version)),
                  if (inspection.replaces case final old?) ...[
                    Gap.sm,
                    Text(l10n.indicatorsReplaces(old)),
                  ],
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text(l10n.commonCancel),
              ),
              FilledButton(
                key: const ValueKey('indicators-install-confirm'),
                onPressed: () => Navigator.pop(context, true),
                child: Text(l10n.indicatorsInstall),
              ),
            ],
          ),
        );
        if (ok != true || !context.mounted) return;
        final r = await cubit.install(file);
        if (!context.mounted) return;
        _snack(
          context,
          r.match(
            (f) => _failureText(context, f),
            (d) => l10n.indicatorsInstalled(d.meta.name),
          ),
        );
    }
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
      style: context.text.labelLarge?.copyWith(color: context.colors.primary),
    ),
  );
}

class _ItemTile extends StatelessWidget {
  const _ItemTile({required this.item, required this.state});

  final ChartIndicator item;
  final IndicatorsState state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final meta = state.metaOf(item);
    final cubit = context.read<IndicatorsCubit>();
    final error = state.results[item.instance]?.error;
    Future<void> run(Future<Failure?> Function() f) async {
      final failure = await f();
      if (failure != null && context.mounted) {
        _snack(context, _failureText(context, failure));
      }
    }

    return ListTile(
      key: ValueKey('indicator-item-${item.instance}'),
      leading: meta == null
          ? null
          : _Swatch(
              color: context.chartColors.series(
                colorSlot(item, meta.series.first),
              ),
            ),
      title: Text(
        indicatorLabel(item, meta),
        style: item.hidden
            ? TextStyle(color: context.colors.onSurfaceVariant)
            : null,
      ),
      subtitle: error == null
          ? null
          : Text(
              l10n.indicatorsComputeFailed(error),
              style: TextStyle(color: context.colors.error),
            ),
      onTap: meta == null
          ? null
          : () => IndicatorSettingsSheet.show(context, item),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            tooltip: item.hidden ? l10n.indicatorsShow : l10n.indicatorsHide,
            icon: Icon(
              item.hidden
                  ? Icons.visibility_off_outlined
                  : Icons.visibility_outlined,
            ),
            onPressed: () => run(() => cubit.toggleHidden(item.instance)),
          ),
          IconButton(
            tooltip: l10n.indicatorsRemove,
            icon: const Icon(Icons.delete_outline),
            onPressed: () => run(() => cubit.remove(item.instance)),
          ),
        ],
      ),
    );
  }
}

class _DefinitionTile extends StatelessWidget {
  const _DefinitionTile({required this.definition});

  final IndicatorDefinition definition;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cubit = context.read<IndicatorsCubit>();
    final meta = definition.meta;
    return ListTile(
      key: ValueKey('indicator-def-${meta.id}'),
      leading: Icon(meta.hasOwnPane ? Icons.waterfall_chart : Icons.show_chart),
      title: Text(meta.name),
      subtitle: Text(
        [
          if (definition.builtin)
            l10n.indicatorsBuiltIn
          else
            l10n.indicatorsCustom,
          if (!definition.builtin) meta.version,
          if (definition.repaints) l10n.indicatorsRepaints,
        ].join(' · '),
      ),
      isThreeLine: definition.repaints,
      onTap: () async {
        final f = await cubit.add(definition);
        if (!context.mounted) return;
        if (f != null) {
          _snack(context, _failureText(context, f));
        } else {
          Navigator.maybePop(context);
        }
      },
      trailing: definition.builtin
          ? const Icon(Icons.add)
          : PopupMenuButton<void>(
              itemBuilder: (_) => [
                PopupMenuItem(
                  onTap: () => _uninstall(context, cubit),
                  child: Text(l10n.indicatorsUninstall),
                ),
              ],
            ),
    );
  }

  Future<void> _uninstall(BuildContext context, IndicatorsCubit cubit) async {
    final l10n = context.l10n;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        content: Text(l10n.indicatorsUninstallConfirm(definition.meta.name)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.indicatorsUninstall),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    final f = await cubit.uninstall(definition.id);
    if (f != null && context.mounted) _snack(context, _failureText(context, f));
  }
}

class _Swatch extends StatelessWidget {
  const _Swatch({required this.color, this.selected = false});

  final Color color;
  final bool selected;

  @override
  Widget build(BuildContext context) => Container(
    width: Sizes.iconLg,
    height: Sizes.iconLg,
    decoration: BoxDecoration(
      color: color,
      shape: BoxShape.circle,
      border: selected
          ? Border.all(color: context.colors.onSurface, width: Spacing.xxs)
          : null,
    ),
  );
}

/// Parameters and series colours of one chart indicator.
class IndicatorSettingsSheet extends StatefulWidget {
  const IndicatorSettingsSheet({required this.item, super.key});

  final ChartIndicator item;

  static Future<void> show(BuildContext context, ChartIndicator item) {
    final cubit = context.read<IndicatorsCubit>();
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => BlocProvider.value(
        value: cubit,
        child: IndicatorSettingsSheet(item: item),
      ),
    );
  }

  @override
  State<IndicatorSettingsSheet> createState() => _IndicatorSettingsSheetState();
}

class _IndicatorSettingsSheetState extends State<IndicatorSettingsSheet> {
  final _form = GlobalKey<FormState>();
  late Map<String, ParamValue> _params = {...widget.item.params};
  late Map<String, int> _colors = {...widget.item.colors};

  /// Bumped on reset so the text fields rebuild with the defaults.
  int _generation = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cubit = context.read<IndicatorsCubit>();
    final meta = cubit.state.metaOf(widget.item);
    final error = cubit.state.results[widget.item.instance]?.error;
    final bottom = MediaQuery.viewInsetsOf(context).bottom;
    return Padding(
      padding: EdgeInsets.only(bottom: bottom),
      child: MaxWidthBox(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            Spacing.lg,
            Spacing.none,
            Spacing.lg,
            Spacing.xl,
          ),
          child: Form(
            key: _form,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  meta?.name ?? widget.item.moduleId,
                  style: context.text.titleLarge,
                ),
                if (meta != null && meta.description.isNotEmpty) ...[
                  Gap.xs,
                  Text(
                    meta.description,
                    style: context.text.bodySmall?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ],
                if (error != null) ...[
                  Gap.sm,
                  Text(
                    l10n.indicatorsComputeFailed(error),
                    style: context.text.bodySmall?.copyWith(
                      color: context.colors.error,
                    ),
                  ),
                ],
                if (meta != null && meta.params.isNotEmpty) ...[
                  Gap.lg,
                  Text(
                    l10n.indicatorsParameters,
                    style: context.text.labelLarge,
                  ),
                  Gap.sm,
                  for (final p in meta.params)
                    Padding(
                      padding: const EdgeInsets.only(bottom: Spacing.md),
                      child: _paramField(context, p),
                    ),
                ],
                if (meta != null && meta.series.isNotEmpty) ...[
                  Gap.sm,
                  Text(l10n.indicatorsColors, style: context.text.labelLarge),
                  Gap.sm,
                  for (final s in meta.series) _colorRow(context, s),
                ],
                Gap.lg,
                Wrap(
                  alignment: WrapAlignment.end,
                  spacing: Spacing.sm,
                  runSpacing: Spacing.sm,
                  children: [
                    if (meta != null)
                      TextButton(
                        onPressed: () => setState(() {
                          _params = {
                            for (final p in meta.params) p.id: p.defaultValue,
                          };
                          _colors = {};
                          _generation++;
                        }),
                        child: Text(l10n.indicatorsReset),
                      ),
                    FilledButton(
                      key: const ValueKey('indicator-apply'),
                      onPressed: () => _apply(context, cubit),
                      child: Text(l10n.indicatorsApply),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _paramField(BuildContext context, ParamSpec p) {
    final l10n = context.l10n;
    final value = _params[p.id] ?? p.defaultValue;
    switch (p.type) {
      case ParamType.toggle:
        return SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(p.label),
          value: value is ToggleParam && value.value,
          onChanged: (v) => setState(() => _params[p.id] = ToggleParam(v)),
        );
      case ParamType.choice:
        return DropdownButtonFormField<String>(
          initialValue: value is ChoiceParam ? value.value : null,
          decoration: InputDecoration(labelText: p.label),
          items: [
            for (final c in p.choices)
              DropdownMenuItem(value: c, child: Text(c)),
          ],
          onChanged: (v) {
            if (v != null) setState(() => _params[p.id] = ChoiceParam(v));
          },
        );
      case ParamType.integer || ParamType.decimal:
        final range = switch (p) {
          ParamSpec(minInt: final lo?, maxInt: final hi?) => ('$lo', '$hi'),
          ParamSpec(minDecimal: final lo?, maxDecimal: final hi?) => (
            paramText(DecimalParam(lo)),
            paramText(DecimalParam(hi)),
          ),
          _ => null,
        };
        return TextFormField(
          key: ValueKey('param-${p.id}-$_generation'),
          initialValue: paramText(value),
          decoration: InputDecoration(
            labelText: p.label,
            helperText: range == null ? null : '${range.$1} – ${range.$2}',
          ),
          keyboardType: TextInputType.numberWithOptions(
            decimal: p.type == ParamType.decimal,
            signed: (p.minInt ?? 0) < 0 || (p.minDecimal ?? 0) < 0,
          ),
          validator: (text) {
            if (p.parse(text ?? '') != null) return null;
            return range == null
                ? l10n.indicatorsInvalidValue
                : l10n.indicatorsOutOfRange(range.$1, range.$2);
          },
          onSaved: (text) {
            final v = p.parse(text ?? '');
            if (v != null) _params[p.id] = v;
          },
        );
    }
  }

  Widget _colorRow(BuildContext context, SeriesSpec s) {
    final palette = context.chartColors.seriesPalette;
    final slot = _colors[s.id] ?? s.color;
    return Padding(
      padding: const EdgeInsets.only(bottom: Spacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(s.label, style: context.text.bodyMedium),
          Gap.xs,
          Wrap(
            spacing: Spacing.xs,
            runSpacing: Spacing.xs,
            children: [
              for (var i = 0; i < palette.length; i++)
                Semantics(
                  selected: i == slot % palette.length,
                  button: true,
                  label: context.l10n.indicatorsColorSlot(i + 1),
                  child: InkResponse(
                    key: ValueKey('color-${s.id}-$i'),
                    radius: Sizes.minTouchTarget / 2,
                    onTap: () => setState(() => _colors[s.id] = i),
                    child: SizedBox.square(
                      dimension: Sizes.minTouchTarget,
                      child: Center(
                        child: _Swatch(
                          color: palette[i],
                          selected: i == slot % palette.length,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _apply(BuildContext context, IndicatorsCubit cubit) async {
    final form = _form.currentState;
    if (form == null || !form.validate()) return;
    form.save();
    final failure = await cubit.update(
      widget.item.copyWith(params: _params, colors: _colors),
    );
    if (!context.mounted) return;
    if (failure != null) {
      _snack(context, _failureText(context, failure));
    } else {
      Navigator.maybePop(context);
    }
  }
}
