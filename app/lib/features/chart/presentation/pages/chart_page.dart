import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sandchart_chart/sandchart_chart.dart';

import 'package:sandchart_mobile/core/di/injection.dart';
import 'package:sandchart_mobile/core/error/failures.dart';
import 'package:sandchart_mobile/core/layout/breakpoints.dart';
import 'package:sandchart_mobile/core/router/routes.dart';
import 'package:sandchart_mobile/core/theme/theme_context.dart';
import 'package:sandchart_mobile/core/theme/tokens.dart';
import 'package:sandchart_mobile/core/widgets/status_views.dart';
import 'package:sandchart_mobile/features/chart/domain/entities/instrument.dart';
import 'package:sandchart_mobile/features/chart/domain/entities/timeframe.dart';
import 'package:sandchart_mobile/features/chart/presentation/bloc/chart_bloc.dart';
import 'package:sandchart_mobile/features/chart/presentation/widgets/chart_surface.dart';
import 'package:sandchart_mobile/features/chart/presentation/widgets/price_level.dart';
import 'package:sandchart_mobile/features/chart/presentation/widgets/timeframe_bar.dart';
import 'package:sandchart_mobile/features/connection/presentation/widgets/connection_indicator.dart';
import 'package:sandchart_mobile/features/market/presentation/widgets/watchlist_pane.dart';
import 'package:sandchart_mobile/l10n/l10n.dart';

/// Opens the alert form for [id] at [price], a decimal string.
typedef SetAlertCallback = void Function(
  BuildContext context,
  InstrumentId id,
  String price,
);

/// The chart route: `/chart/:symbol/:tf?source=&level=`. The path is the
/// truth: picking a pair or timeframe navigates, and the page reopens the
/// [ChartBloc] session when its parameters change.
class ChartPage extends StatefulWidget {
  const ChartPage({
    required this.symbol,
    required this.timeframe,
    this.source,
    this.level,
    this.onSetAlert,
    super.key,
  });

  final String symbol;
  final String timeframe;

  /// The pair's engine module; `null` means `binance`.
  final String? source;

  /// A price (decimal string) to mark, from an alert notification.
  final String? level;

  /// Opens the alert form at a price (decimal string). Wired by the router,
  /// since the chart feature does not know the alerts feature's cubit.
  final SetAlertCallback? onSetAlert;

  InstrumentId get id => InstrumentId(
    source: source ?? InstrumentId.defaultSource,
    symbol: symbol,
  );

  Timeframe get tf => Timeframe.tryParse(timeframe) ?? Timeframe.fallback;

  @override
  State<ChartPage> createState() => _ChartPageState();
}

class _ChartPageState extends State<ChartPage> {
  late final ChartBloc _bloc = getIt<ChartBloc>()
    ..add(ChartOpened(widget.id, widget.tf));
  late final AppLifecycleListener _lifecycle;
  bool _paused = false;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onStateChange: _onLifecycle);
  }

  void _onLifecycle(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.paused || AppLifecycleState.hidden:
        if (!_paused) {
          _paused = true;
          _bloc.add(const ChartPaused());
        }
      case AppLifecycleState.resumed:
        if (_paused) {
          _paused = false;
          _bloc.add(const ChartResumed());
        }
      case AppLifecycleState.inactive || AppLifecycleState.detached:
        break;
    }
  }

  @override
  void didUpdateWidget(ChartPage old) {
    super.didUpdateWidget(old);
    if (old.id != widget.id || old.tf != widget.tf) {
      _bloc.add(ChartOpened(widget.id, widget.tf));
    }
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _bloc.close().ignore();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => BlocProvider.value(
    value: _bloc,
    child: ChartView(level: widget.level, onSetAlert: widget.onSetAlert),
  );
}

/// Split from [ChartPage] so widget tests can pump it with a mocked bloc.
class ChartView extends StatelessWidget {
  const ChartView({this.level, this.onSetAlert, super.key});

  final String? level;
  final SetAlertCallback? onSetAlert;

  Future<void> _search(BuildContext context, ChartState state) async {
    final picked = await context.push<Instrument>(AppRoutes.search);
    if (picked == null || !context.mounted) return;
    context.go(_location(picked.id, state.timeframe));
  }

  static String _location(InstrumentId id, Timeframe tf) => AppRoutes.chart(
    id.symbol,
    tf.code,
    source: id.source == InstrumentId.defaultSource ? null : id.source,
  );

  @override
  Widget build(BuildContext context) => BlocBuilder<ChartBloc, ChartState>(
    buildWhen: (a, b) =>
        a.status != b.status ||
        a.id != b.id ||
        a.timeframe != b.timeframe ||
        a.instrument != b.instrument ||
        a.candles.isEmpty != b.candles.isEmpty ||
        a.warning != b.warning ||
        a.moduleOff != b.moduleOff ||
        a.live != b.live ||
        a.loadingOlder != b.loadingOlder,
    builder: (context, state) => Scaffold(
      appBar: AppBar(
        title: Text(
          _title(state),
          style: context.text.titleMedium,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          const Center(child: ConnectionIndicator()),
          IconButton(
            key: const ValueKey('chart-replay'),
            tooltip: context.l10n.replayOpenFromChart,
            icon: const Icon(Icons.history),
            onPressed: state.id == null
                ? null
                : () => context.push(
                    AppRoutes.replay(
                      state.id!.symbol,
                      state.timeframe.code,
                      source: state.id!.source == InstrumentId.defaultSource
                          ? null
                          : state.id!.source,
                    ),
                  ),
          ),
          IconButton(
            tooltip: context.l10n.chartSearchPairs,
            icon: const Icon(Icons.search),
            onPressed: () => _search(context, state),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            TimeframeBar(
              selected: state.timeframe,
              onSelected: (tf) {
                final id = state.id;
                if (id != null) context.go(_location(id, tf));
              },
            ),
            const Divider(height: Sizes.dividerThickness),
            Expanded(child: _panes(context, state)),
          ],
        ),
      ),
    ),
  );

  String _title(ChartState state) {
    final instrument = state.instrument;
    final name = instrument != null && instrument.id == state.id
        ? instrument.displayName
        : state.id?.symbol ?? '';
    return '$name · ${state.timeframe.code}';
  }

  /// On expanded windows the watchlist sits beside the chart.
  Widget _panes(BuildContext context, ChartState state) {
    final body = _body(context, state);
    // Tablets only: a phone in landscape is wide but too short for two panes.
    final tablet =
        context.windowSize.isExpanded &&
        MediaQuery.sizeOf(context).shortestSide >= WindowSize.mediumMin;
    if (!tablet) return body;
    return Row(
      children: [
        Expanded(child: body),
        const VerticalDivider(width: Sizes.dividerThickness),
        SizedBox(
          width: Sizes.railWidth + Sizes.railExtendedWidth,
          child: WatchlistPane(
            selected: state.id,
            onSelect: (id) => context.go(_location(id, state.timeframe)),
          ),
        ),
      ],
    );
  }

  Widget _body(BuildContext context, ChartState state) {
    switch (state.status) {
      case ChartStatus.initial || ChartStatus.loading:
        return const LoadingView();
      case ChartStatus.failure:
        return MessageView(
          icon: Icons.error_outline,
          title: context.l10n.chartLoadFailed,
          message: _failureText(context, state.failure),
          action: OutlinedButton(
            onPressed: () =>
                context.read<ChartBloc>().add(const ChartRetried()),
            child: Text(context.l10n.commonRetry),
          ),
        );
      case ChartStatus.ready:
        if (state.candles.isEmpty) {
          return MessageView(
            icon: Icons.candlestick_chart_outlined,
            title: context.l10n.chartNoCandles,
          );
        }
        final scale = state.instrument?.priceScale;
        final ticks = level == null || scale == null
            ? null
            : parseTicks(level!, scale);
        final banner = _banner(context, state);
        return Stack(
          children: [
            Positioned.fill(
              child: ChartSurface(
                key: ValueKey(state.seriesId),
                priceLevels: [?ticks],
                setAlertLabel: context.l10n.chartSetAlert,
                onSetAlert: switch ((onSetAlert, state.id, scale)) {
                  (final open?, final id?, final scale?) => (ticks) => open(
                    context,
                    id,
                    formatTicks(ticks, scale),
                  ),
                  _ => null,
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
            if (state.loadingOlder)
              Positioned(
                top: Spacing.sm,
                left: Spacing.sm,
                child: Semantics(
                  label: context.l10n.chartLoadingOlder,
                  child: const SizedBox.square(
                    dimension: Sizes.iconMd,
                    child: CircularProgressIndicator(
                      strokeWidth: Sizes.dividerThickness * 2,
                    ),
                  ),
                ),
              ),
          ],
        );
    }
  }

  Widget? _banner(BuildContext context, ChartState state) {
    final l10n = context.l10n;
    final text = switch (state) {
      ChartState(:final moduleOff?) => l10n.chartModuleOff(moduleOff),
      ChartState(live: LiveStatus.disconnected) => l10n.chartReconnecting,
      ChartState(warning: _?) => l10n.chartCachedWarning,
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

  static String _failureText(BuildContext context, Failure? failure) {
    final l10n = context.l10n;
    return switch (failure) {
      ProviderFailure() || NetworkFailure() => l10n.chartErrorProvider,
      StorageFailure() => l10n.chartErrorStorage,
      InvalidInputFailure() => l10n.chartErrorUnknownPair,
      _ => l10n.chartErrorOther,
    };
  }
}
