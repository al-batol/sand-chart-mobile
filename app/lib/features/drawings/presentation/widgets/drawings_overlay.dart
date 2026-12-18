import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sandchart_chart/sandchart_chart.dart';

import 'package:sandchart_mobile/core/di/injection.dart';
import 'package:sandchart_mobile/core/theme/theme_context.dart';
import 'package:sandchart_mobile/core/theme/tokens.dart';
import 'package:sandchart_mobile/features/chart/domain/entities/instrument.dart';
import 'package:sandchart_mobile/features/chart/domain/entities/timeframe.dart';
import 'package:sandchart_mobile/features/drawings/domain/entities/drawing.dart';
import 'package:sandchart_mobile/features/drawings/presentation/bloc/drawings_bloc.dart';
import 'package:sandchart_mobile/features/drawings/presentation/mappers/drawing_view_mapper.dart';
import 'package:sandchart_mobile/features/drawings/presentation/widgets/drawing_style_sheet.dart';
import 'package:sandchart_mobile/features/drawings/presentation/widgets/drawing_text_sheet.dart';
import 'package:sandchart_mobile/features/drawings/presentation/widgets/tool_labels.dart';
import 'package:sandchart_mobile/features/drawings/presentation/widgets/tool_palette_sheet.dart';
import 'package:sandchart_mobile/l10n/l10n.dart';

/// The drawings of [instrument] over a `SandchartChart` that shares [chart]:
/// put both in one `Stack`, this on top. Loads and saves through the engine,
/// keeps the undo history and shows the drawing tools at the bottom right.
class DrawingsOverlay extends StatelessWidget {
  const DrawingsOverlay({
    required this.chart,
    required this.instrument,
    required this.timeframe,
    this.bars = 0,
    this.bloc,
    super.key,
  });

  final ChartController chart;

  /// The pair on the chart; nothing shows before it is known.
  final Instrument? instrument;
  final Timeframe timeframe;

  /// Changes when bars are loaded or a bar closes: position outcomes are
  /// worked out again.
  final Object? bars;

  /// For tests; the app makes one.
  final DrawingsBloc? bloc;

  @override
  Widget build(BuildContext context) {
    final view = _DrawingsView(
      chart: chart,
      instrument: instrument,
      timeframe: timeframe,
      bars: bars,
    );
    final b = bloc;
    return b == null
        ? BlocProvider(create: (_) => getIt<DrawingsBloc>(), child: view)
        : BlocProvider.value(value: b, child: view);
  }
}

class _DrawingsView extends StatefulWidget {
  const _DrawingsView({
    required this.chart,
    required this.instrument,
    required this.timeframe,
    required this.bars,
  });

  final ChartController chart;
  final Instrument? instrument;
  final Timeframe timeframe;
  final Object? bars;

  @override
  State<_DrawingsView> createState() => _DrawingsViewState();
}

class _DrawingsViewState extends State<_DrawingsView> {
  final DrawingController _drawings = DrawingController();

  DrawingsBloc get _bloc => context.read<DrawingsBloc>();

  @override
  void initState() {
    super.initState();
    _drawings
      ..onCommit = _onCommit
      ..onTextNeeded = _onTextNeeded;
    final s = _bloc.state;
    if (s.status != DrawingsStatus.initial) _show(s);
    _open();
  }

  @override
  void didUpdateWidget(_DrawingsView old) {
    super.didUpdateWidget(old);
    if (old.instrument != widget.instrument ||
        old.timeframe != widget.timeframe) {
      if (old.instrument?.id != widget.instrument?.id) {
        _drawings.selectTool(null);
      }
      _open();
    } else if (old.bars != widget.bars) {
      _bloc.add(const DrawingsOutcomesRequested());
    }
  }

  @override
  void dispose() {
    _drawings.dispose();
    super.dispose();
  }

  void _open() {
    final i = widget.instrument;
    if (i == null) return;
    _bloc.add(DrawingsOpened(i.id, widget.timeframe, i.priceScale));
  }

  void _show(DrawingsState s) {
    _drawings
      ..setDrawings(DrawingViewMapper.toChartList(s.drawings))
      ..setOutcomes({
        for (final e in s.outcomes.entries)
          e.key: DrawingViewMapper.outcome(e.value),
      });
  }

  void _onCommit(List<DrawingChange> changes) {
    final s = _bloc.state;
    final id = s.id;
    if (id == null) return;
    final stored = {for (final d in s.drawings) d.id: d};
    Drawing? view(ChartDrawing? d) => d == null
        ? null
        : DrawingViewMapper.fromChart(
            d,
            instrument: id,
            priceScale: stored[d.id]?.priceScale ?? s.priceScale,
          );
    _bloc.add(
      DrawingsStepCommitted([
        for (final c in changes)
          DrawingEdit(
            before: c.before == null ? null : stored[c.id] ?? view(c.before),
            after: view(c.after),
          ),
      ]),
    );
  }

  Future<void> _onTextNeeded(ChartDrawing draft) async {
    final text = await DrawingTextSheet.show(
      context,
      note: draft.body is NoteBody,
    );
    if (text != null && mounted) _drawings.commitText(draft, text);
  }

  Future<void> _editText(ChartDrawing d) async {
    final spec = toolFor(d.body).text;
    if (spec == null) return;
    final text = await DrawingTextSheet.show(
      context,
      note: d.body is NoteBody,
      initial: spec.get(d.body),
    );
    if (text != null && mounted) _drawings.editText(d.id, text);
  }

  DrawingTheme _theme(BuildContext context) {
    final c = context.chartColors;
    final l = context.l10n;
    return DrawingTheme(
      palette: c.seriesPalette,
      background: c.background,
      foreground: c.axisText,
      up: c.up,
      down: c.down,
      positionProfit: c.positionProfit,
      positionRisk: c.positionRisk,
      labelStyle: (context.text.labelSmall ?? const TextStyle()).copyWith(
        color: c.axisText,
      ),
      handleSize: Sizes.drawingHandle,
      labels: DrawingLabels(
        take: l.drawingsTake,
        stop: l.drawingsStop,
        rr: l.drawingsRr,
        open: l.drawingsOpen,
      ),
    );
  }

  BarStep get _step => switch (widget.timeframe.fixedDuration) {
    final d? => BarStep.fixed(d.inMilliseconds),
    null => const BarStep.month(),
  };

  void _showFailure(BuildContext context, DrawingsState s) {
    final l = context.l10n;
    ScaffoldMessenger.maybeOf(context)
      ?..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            s.status == DrawingsStatus.failure
                ? l.drawingsLoadFailed
                : l.drawingsSaveFailed,
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.instrument == null) return const SizedBox.shrink();
    return MultiBlocListener(
      listeners: [
        // The chart's own edits are already on screen; take the list when it
        // changed otherwise.
        BlocListener<DrawingsBloc, DrawingsState>(
          listenWhen: (a, b) =>
              a.revision != b.revision || a.status != b.status || a.id != b.id,
          listener: (_, s) => _show(s),
        ),
        BlocListener<DrawingsBloc, DrawingsState>(
          listenWhen: (a, b) => a.outcomes != b.outcomes,
          listener: (_, s) => _drawings.setOutcomes({
            for (final e in s.outcomes.entries)
              e.key: DrawingViewMapper.outcome(e.value),
          }),
        ),
        BlocListener<DrawingsBloc, DrawingsState>(
          listenWhen: (a, b) => b.failure != null && a.failure != b.failure,
          listener: _showFailure,
        ),
      ],
      child: Stack(
        children: [
          Positioned.fill(
            child: DrawingLayer(
              chart: widget.chart,
              drawings: _drawings,
              step: _step,
              theme: _theme(context),
            ),
          ),
          Positioned(
            top: Spacing.sm,
            right: Sizes.priceAxisWidth + Spacing.sm,
            child: _SelectionBar(controller: _drawings, onEditText: _editText),
          ),
          Positioned(
            right: Sizes.priceAxisWidth + Spacing.sm,
            bottom: Sizes.timeAxisHeight + Spacing.sm,
            child: _Toolbar(controller: _drawings),
          ),
        ],
      ),
    );
  }
}

/// Tools, undo and redo; while a tool is picked, its name and a stop button.
class _Toolbar extends StatelessWidget {
  const _Toolbar({required this.controller});

  final DrawingController controller;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) => BlocBuilder<DrawingsBloc, DrawingsState>(
        buildWhen: (a, b) =>
            a.canUndo != b.canUndo ||
            a.canRedo != b.canRedo ||
            a.status != b.status,
        builder: (context, s) {
          final tool = controller.tool;
          return _Bar(
            children: [
              if (tool != null) ...[
                Padding(
                  padding: const EdgeInsets.only(left: Spacing.sm),
                  child: Icon(toolIcon(tool), size: Sizes.iconSm),
                ),
                Gap.xs,
                ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: Sizes.railExtendedWidth,
                  ),
                  child: Text(
                    context.toolName(tool),
                    key: const ValueKey('drawings-active-tool'),
                    overflow: TextOverflow.ellipsis,
                    style: context.text.labelLarge,
                  ),
                ),
                IconButton(
                  key: const ValueKey('drawings-stop'),
                  tooltip: l.drawingsStopDrawing,
                  icon: const Icon(Icons.close),
                  onPressed: () => controller.selectTool(null),
                ),
              ] else ...[
                IconButton(
                  key: const ValueKey('drawings-undo'),
                  tooltip: l.drawingsUndo,
                  icon: const Icon(Icons.undo),
                  onPressed: s.canUndo
                      ? () => context.read<DrawingsBloc>().add(
                          const DrawingsUndone(),
                        )
                      : null,
                ),
                IconButton(
                  key: const ValueKey('drawings-redo'),
                  tooltip: l.drawingsRedo,
                  icon: const Icon(Icons.redo),
                  onPressed: s.canRedo
                      ? () => context.read<DrawingsBloc>().add(
                          const DrawingsRedone(),
                        )
                      : null,
                ),
                IconButton.filledTonal(
                  key: const ValueKey('drawings-tools'),
                  tooltip: l.drawingsTools,
                  icon: const Icon(Icons.draw_outlined),
                  onPressed: s.status == DrawingsStatus.ready
                      ? () => ToolPaletteSheet.show(context, controller)
                      : null,
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

/// Actions on the selected drawing.
class _SelectionBar extends StatelessWidget {
  const _SelectionBar({required this.controller, required this.onEditText});

  final DrawingController controller;
  final ValueChanged<ChartDrawing> onEditText;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final d = controller.selected;
        if (d == null || controller.tool != null) {
          return const SizedBox.shrink();
        }
        final hasText = toolFor(d.body).text != null;
        return _Bar(
          key: const ValueKey('drawings-selection'),
          children: [
            IconButton(
              key: const ValueKey('drawing-style'),
              tooltip: l.drawingsStyle,
              icon: const Icon(Icons.palette_outlined),
              onPressed: d.locked
                  ? null
                  : () => DrawingStyleSheet.show(context, controller, d.id),
            ),
            if (hasText)
              IconButton(
                key: const ValueKey('drawing-edit-text'),
                tooltip: l.drawingsEditText,
                icon: const Icon(Icons.edit_outlined),
                onPressed: d.locked ? null : () => onEditText(d),
              ),
            IconButton(
              key: const ValueKey('drawing-lock'),
              tooltip: d.locked ? l.drawingsUnlock : l.drawingsLock,
              icon: Icon(
                d.locked ? Icons.lock_outline : Icons.lock_open_outlined,
              ),
              onPressed: () =>
                  controller.update(d.id, (x) => x.copyWith(locked: !x.locked)),
            ),
            IconButton(
              key: const ValueKey('drawing-hide'),
              tooltip: l.drawingsHide,
              icon: const Icon(Icons.visibility_off_outlined),
              onPressed: () =>
                  controller.update(d.id, (x) => x.copyWith(hidden: true)),
            ),
            IconButton(
              key: const ValueKey('drawing-delete'),
              tooltip: l.drawingsDelete,
              icon: const Icon(Icons.delete_outline),
              onPressed: d.locked ? null : controller.deleteSelected,
            ),
          ],
        );
      },
    );
  }
}

/// A rounded strip of controls over the chart.
class _Bar extends StatelessWidget {
  const _Bar({required this.children, super.key});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Material(
    color: context.colors.surfaceContainerHigh,
    elevation: Spacing.xxs,
    borderRadius: Radii.xlAll,
    clipBehavior: Clip.antiAlias,
    child: Row(mainAxisSize: MainAxisSize.min, children: children),
  );
}
