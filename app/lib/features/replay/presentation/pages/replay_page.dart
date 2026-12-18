import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sandchart_mobile/core/di/injection.dart';
import 'package:sandchart_mobile/core/error/failures.dart';
import 'package:sandchart_mobile/core/layout/breakpoints.dart';
import 'package:sandchart_mobile/core/theme/theme_context.dart';
import 'package:sandchart_mobile/core/theme/tokens.dart';
import 'package:sandchart_mobile/core/widgets/status_views.dart';
import 'package:sandchart_mobile/features/chart/domain/entities/instrument.dart';
import 'package:sandchart_mobile/features/chart/domain/entities/timeframe.dart';
import 'package:sandchart_mobile/features/chart/presentation/widgets/timeframe_bar.dart';
import 'package:sandchart_mobile/features/replay/domain/entities/replay_snapshot.dart';
import 'package:sandchart_mobile/features/replay/presentation/bloc/replay_bloc.dart';
import 'package:sandchart_mobile/features/replay/presentation/widgets/order_ticket_sheet.dart';
import 'package:sandchart_mobile/features/replay/presentation/widgets/replay_chart.dart';
import 'package:sandchart_mobile/features/replay/presentation/widgets/replay_controls.dart';
import 'package:sandchart_mobile/features/replay/presentation/widgets/replay_status_line.dart';
import 'package:sandchart_mobile/features/replay/presentation/widgets/replay_trade_panel.dart';
import 'package:sandchart_mobile/features/replay/presentation/widgets/start_picker_bar.dart';
import 'package:sandchart_mobile/l10n/l10n.dart';

/// The replay route, `/replay/:symbol/:tf?source=`, full screen: pick a
/// start on the pair's chart, then step or play bar by bar and trade.
/// Leaving ends the engine's session.
class ReplayPage extends StatefulWidget {
  const ReplayPage({
    required this.symbol,
    required this.timeframe,
    this.source,
    super.key,
  });

  final String symbol;
  final String timeframe;
  final String? source;

  InstrumentId get id => InstrumentId(
    source: source ?? InstrumentId.defaultSource,
    symbol: symbol,
  );

  Timeframe get tf => Timeframe.tryParse(timeframe) ?? Timeframe.fallback;

  @override
  State<ReplayPage> createState() => _ReplayPageState();
}

class _ReplayPageState extends State<ReplayPage> {
  late final ReplayBloc _bloc = getIt<ReplayBloc>()
    ..add(ReplayOpened(widget.id, widget.tf));

  /// Pauses play when the app is hidden.
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onHide: () => _bloc.add(const ReplayPaused()),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _bloc.close().ignore();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      BlocProvider.value(value: _bloc, child: const ReplayView());
}

/// Split from [ReplayPage] so widget tests can pump it with a mocked bloc.
class ReplayView extends StatefulWidget {
  const ReplayView({super.key});

  @override
  State<ReplayView> createState() => _ReplayViewState();
}

class _ReplayViewState extends State<ReplayView> {
  int? _picked;

  Future<bool> _confirmLeave(BuildContext context) async {
    final bloc = context.read<ReplayBloc>();
    final state = bloc.state;
    if (!state.unsaved || state.trades.isEmpty) return true;
    final l10n = context.l10n;
    final leave = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.replayLeaveTitle),
        content: Text(l10n.replayLeaveBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.replayStay),
          ),
          TextButton(
            key: const ValueKey('replay-leave-share'),
            onPressed: () {
              Navigator.pop(context, false);
              bloc.add(const ReplayShareRequested());
            },
            child: Text(l10n.replayShareFirst),
          ),
          TextButton(
            key: const ValueKey('replay-leave'),
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.replayLeave),
          ),
        ],
      ),
    );
    return leave ?? false;
  }

  /// The button's box, where the share sheet points on tablets.
  static (double, double, double, double)? _origin(BuildContext context) {
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.hasSize) return null;
    final at = box.localToGlobal(Offset.zero);
    return (at.dx, at.dy, box.size.width, box.size.height);
  }

  void _notify(BuildContext context, ReplayState state) {
    final l10n = context.l10n;
    final text = switch (state) {
      ReplayState(:final failure?) => _failureText(context, failure),
      ReplayState(:final newlyCancelled) when newlyCancelled.isNotEmpty =>
        l10n.replayOrdersCancelled(
          newlyCancelled.map((c) => '#${c.id}').join(', '),
        ),
      _ => null,
    };
    if (text == null) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
    context.read<ReplayBloc>().add(const ReplayNoticeDismissed());
  }

  static String _failureText(BuildContext context, Failure failure) {
    final l10n = context.l10n;
    return switch (failure) {
      // The engine's own words: a rule the user's input broke.
      InvalidInputFailure(:final message) => message,
      ProviderFailure() || NetworkFailure() => l10n.chartErrorProvider,
      StorageFailure() => l10n.chartErrorStorage,
      _ => l10n.chartErrorOther,
    };
  }

  @override
  Widget build(BuildContext context) => BlocConsumer<ReplayBloc, ReplayState>(
    listenWhen: (a, b) => a.noticeId != b.noticeId,
    listener: _notify,
    buildWhen: (a, b) =>
        a.status != b.status ||
        a.instrument != b.instrument ||
        a.timeframe != b.timeframe ||
        a.session?.base != b.session?.base ||
        a.session?.finished != b.session?.finished ||
        a.session?.atEnd != b.session?.atEnd ||
        a.session?.newerError != b.session?.newerError ||
        a.loadingOlder != b.loadingOlder ||
        a.filing != b.filing,
    builder: (context, state) => PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        if (await _confirmLeave(context) && context.mounted) context.pop();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            _title(context, state),
            style: context.text.titleMedium,
            overflow: TextOverflow.ellipsis,
          ),
          actions: [
            if (state.status != ReplayStatus.starting)
              IconButton(
                key: const ValueKey('replay-open-file'),
                tooltip: context.l10n.replayOpenFile,
                icon: const Icon(Icons.folder_open),
                onPressed: state.filing
                    ? null
                    : () async {
                        final bloc = context.read<ReplayBloc>();
                        if (await _confirmLeave(context)) {
                          bloc.add(const ReplayOpenFileRequested());
                        }
                      },
              ),
            if (state.status == ReplayStatus.ready)
              Builder(
                builder: (context) => IconButton(
                  key: const ValueKey('replay-share'),
                  tooltip: context.l10n.replayShare,
                  icon: const Icon(Icons.ios_share),
                  onPressed: state.filing
                      ? null
                      : () => context.read<ReplayBloc>().add(
                          ReplayShareRequested(origin: _origin(context)),
                        ),
                ),
              ),
            if (state.status == ReplayStatus.ready)
              IconButton(
                key: const ValueKey('replay-restart'),
                tooltip: context.l10n.replayNewStart,
                icon: const Icon(Icons.restart_alt),
                onPressed: () async {
                  final bloc = context.read<ReplayBloc>();
                  if (await _confirmLeave(context)) {
                    bloc.add(const ReplayRestarted());
                  }
                },
              ),
          ],
        ),
        body: SafeArea(
          top: false,
          child: Column(
            children: [
              _timeframes(context, state),
              const Divider(height: Sizes.dividerThickness),
              Expanded(child: _panes(context, state)),
              if (state.status == ReplayStatus.picking ||
                  state.status == ReplayStatus.starting)
                StartPickerBar(picked: _picked),
              if (state.status == ReplayStatus.ready) ...[
                const Divider(height: Sizes.dividerThickness),
                ReplayStatusLine(
                  onTap: _tablet(context)
                      ? null
                      : () => ReplayTradePanel.show(context),
                ),
                const ReplayControls(onTicket: OrderTicketSheet.show),
              ],
            ],
          ),
        ),
      ),
    ),
  );

  String _title(BuildContext context, ReplayState state) {
    final name = state.instrument?.displayName ?? state.id?.symbol ?? '';
    final base = state.session?.base;
    final tf = base == null || base == state.timeframe
        ? state.timeframe.code
        : '${state.timeframe.code} · ${context.l10n.replayStepsOf(base.code)}';
    return context.l10n.replayTitle(name, tf);
  }

  /// While picking every timeframe; in a session those built from its base.
  Widget _timeframes(BuildContext context, ReplayState state) {
    final base = state.session?.base;
    return TimeframeBar(
      selected: state.timeframe,
      enabled: base == null ? null : (tf) => replayTimeframeBuilds(tf, base),
      onSelected: (tf) =>
          context.read<ReplayBloc>().add(ReplayTimeframeChanged(tf)),
    );
  }

  /// Tablets only: a phone in landscape is wide but too short for two panes.
  static bool _tablet(BuildContext context) =>
      context.windowSize.isExpanded &&
      MediaQuery.sizeOf(context).shortestSide >= WindowSize.mediumMin;

  /// On tablets the trade panel sits beside the chart while a session runs.
  Widget _panes(BuildContext context, ReplayState state) {
    final body = _body(context, state);
    if (state.status != ReplayStatus.ready || !_tablet(context)) return body;
    return Row(
      children: [
        Expanded(child: body),
        const VerticalDivider(width: Sizes.dividerThickness),
        const SizedBox(
          width: Sizes.railWidth + Sizes.railExtendedWidth,
          child: ReplayTradePanel(),
        ),
      ],
    );
  }

  Widget _body(BuildContext context, ReplayState state) {
    switch (state.status) {
      case ReplayStatus.initial || ReplayStatus.loadingStart:
        return const LoadingView();
      case ReplayStatus.failure:
        return MessageView(
          icon: Icons.error_outline,
          title: context.l10n.chartLoadFailed,
          action: OutlinedButton(
            onPressed: () {
              final id = state.id;
              if (id != null) {
                context.read<ReplayBloc>().add(
                  ReplayOpened(id, state.timeframe),
                );
              }
            },
            child: Text(context.l10n.commonRetry),
          ),
        );
      case ReplayStatus.picking || ReplayStatus.starting || ReplayStatus.ready:
        final banner = _banner(context, state);
        return Stack(
          children: [
            Positioned.fill(
              child: ReplayChart(
                key: const ValueKey('replay-chart'),
                onCrosshair: (time) {
                  if (time != _picked) setState(() => _picked = time);
                },
              ),
            ),
            if (banner != null)
              Positioned(
                top: Spacing.sm,
                left: Spacing.sm,
                right: Spacing.sm,
                child: Center(child: banner),
              ),
            if (state.status == ReplayStatus.starting || state.loadingOlder)
              const Positioned(
                top: Spacing.sm,
                left: Spacing.sm,
                child: SizedBox.square(
                  dimension: Sizes.iconMd,
                  child: CircularProgressIndicator(
                    strokeWidth: Sizes.dividerThickness * 2,
                  ),
                ),
              ),
          ],
        );
    }
  }

  Widget? _banner(BuildContext context, ReplayState state) {
    final s = state.session;
    if (s == null) return null;
    final l10n = context.l10n;
    final text = switch (s) {
      ReplaySnapshot(finished: true) => l10n.replayCaughtUp,
      ReplaySnapshot(atEnd: true) => l10n.replayAtEnd,
      ReplaySnapshot(newerError: _?) => l10n.replayNewerFailed,
      _ => null,
    };
    if (text == null) return null;
    return Material(
      color: context.colors.surfaceContainerHigh,
      shape: const StadiumBorder(),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: Spacing.md,
          vertical: Spacing.xs,
        ),
        child: Text(
          text,
          style: context.text.labelMedium,
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
