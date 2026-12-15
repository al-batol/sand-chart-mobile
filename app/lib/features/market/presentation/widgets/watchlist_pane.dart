import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sandchart_chart/sandchart_chart.dart';

import 'package:sandchart_mobile/core/router/routes.dart';
import 'package:sandchart_mobile/core/theme/theme_context.dart';
import 'package:sandchart_mobile/core/theme/tokens.dart';
import 'package:sandchart_mobile/core/theme/typography.dart';
import 'package:sandchart_mobile/core/widgets/status_views.dart';
import 'package:sandchart_mobile/features/chart/domain/entities/instrument.dart';
import 'package:sandchart_mobile/features/market/domain/entities/quote.dart';
import 'package:sandchart_mobile/features/market/domain/entities/watchlist_item.dart';
import 'package:sandchart_mobile/features/market/presentation/cubit/watchlist_cubit.dart';
import 'package:sandchart_mobile/features/market/presentation/widgets/market_text.dart';
import 'package:sandchart_mobile/l10n/l10n.dart';

/// Opens pair search and adds the chosen pair to the watchlist.
Future<void> addPairFromSearch(BuildContext context) async {
  final cubit = context.read<WatchlistCubit>();
  final chosen = await context.push<Instrument>(AppRoutes.search);
  if (chosen != null) await cubit.add(chosen.id);
}

/// The watchlist with live 24 h quotes: tap to open, drag to reorder, swipe to
/// remove. Needs the app-wide [WatchlistCubit] above it.
///
/// Used by the watchlist tab and, on expanded windows, beside the chart
/// (the chart feature passes [selected] and [onSelect]).
class WatchlistPane extends StatefulWidget {
  const WatchlistPane({required this.onSelect, this.selected, super.key});

  final ValueChanged<InstrumentId> onSelect;

  /// The pair on screen, highlighted.
  final InstrumentId? selected;

  @override
  State<WatchlistPane> createState() => _WatchlistPaneState();
}

class _WatchlistPaneState extends State<WatchlistPane> {
  late final WatchlistCubit _cubit = context.read<WatchlistCubit>();

  @override
  void initState() {
    super.initState();
    _cubit.startQuotePolling();
    if (_cubit.state.status == WatchlistStatus.initial) {
      _cubit.load().ignore();
    }
  }

  @override
  void dispose() {
    _cubit.stopQuotePolling();
    super.dispose();
  }

  @override
  Widget build(
    BuildContext context,
  ) => BlocConsumer<WatchlistCubit, WatchlistState>(
    listenWhen: (a, b) =>
        b.editFailure != null && a.editFailure != b.editFailure,
    listener: (context, state) => ScaffoldMessenger.maybeOf(context)
        ?.showSnackBar(SnackBar(content: Text(context.l10n.marketEditFailed))),
    builder: (context, state) => switch (state.status) {
      WatchlistStatus.initial || WatchlistStatus.loading => const LoadingView(),
      WatchlistStatus.failure => ErrorView(
        message: marketFailureText(context, state.failure!),
        onRetry: _cubit.load,
      ),
      WatchlistStatus.ready when state.items.isEmpty => MessageView(
        icon: Icons.star_border,
        title: context.l10n.marketWatchlistEmptyTitle,
        message: context.l10n.marketWatchlistEmptyMessage,
        action: FilledButton.icon(
          onPressed: () => addPairFromSearch(context),
          icon: const Icon(Icons.add),
          label: Text(context.l10n.marketAddPairs),
        ),
      ),
      WatchlistStatus.ready => _List(
        state: state,
        selected: widget.selected,
        onSelect: widget.onSelect,
      ),
    },
  );
}

class _List extends StatelessWidget {
  const _List({
    required this.state,
    required this.selected,
    required this.onSelect,
  });

  final WatchlistState state;
  final InstrumentId? selected;
  final ValueChanged<InstrumentId> onSelect;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<WatchlistCubit>();
    return Column(
      children: [
        if (state.quotesFailure != null)
          Padding(
            padding: const EdgeInsets.all(Spacing.sm),
            child: Text(
              context.l10n.marketQuotesFailed,
              style: context.text.bodySmall?.copyWith(
                color: context.colors.error,
              ),
            ),
          ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: cubit.load,
            child: ReorderableListView.builder(
              buildDefaultDragHandles: false,
              itemCount: state.items.length,
              onReorderItem: cubit.move,
              itemBuilder: (context, index) {
                final item = state.items[index];
                return _Row(
                  key: ValueKey(item.id.key),
                  index: index,
                  item: item,
                  quote: state.quotes[item.id],
                  selected: item.id == selected,
                  onTap: () => onSelect(item.id),
                  onRemove: () => cubit.remove(item.id),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.index,
    required this.item,
    required this.quote,
    required this.selected,
    required this.onTap,
    required this.onRemove,
    super.key,
  });

  final int index;
  final WatchlistItem item;
  final Quote? quote;
  final bool selected;
  final VoidCallback onTap;
  final Future<void> Function() onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final instrument = item.instrument;
    return Dismissible(
      key: ValueKey('dismiss-${item.id.key}'),
      direction: DismissDirection.endToStart,
      background: ColoredBox(
        color: context.colors.errorContainer,
        child: Align(
          alignment: AlignmentDirectional.centerEnd,
          child: Padding(
            padding: const EdgeInsetsDirectional.only(end: Spacing.lg),
            child: Icon(
              Icons.delete_outline,
              color: context.colors.onErrorContainer,
              semanticLabel: l10n.marketRemoveFromWatchlist,
            ),
          ),
        ),
      ),
      // The cubit removes the row; the list rebuilds without it, so the
      // Dismissible itself never has to leave the tree.
      confirmDismiss: (_) async {
        await onRemove();
        return false;
      },
      child: ListTile(
        selected: selected,
        onTap: onTap,
        // Price and change sit in the title and subtitle rows, not in
        // `trailing`, so the tile grows with large text instead of clipping.
        title: Row(
          children: [
            Expanded(
              child: Text(item.id.symbol, overflow: TextOverflow.ellipsis),
            ),
            Gap.sm,
            _Price(instrument: instrument, quote: quote),
          ],
        ),
        subtitle: Row(
          children: [
            Expanded(
              child: Text(
                instrument == null
                    ? item.id.source
                    : '${instrument.displayName} · ${item.id.source}',
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Gap.sm,
            _Change(quote: quote),
          ],
        ),
        trailing: ReorderableDragStartListener(
          index: index,
          child: SizedBox.square(
            dimension: Sizes.minTouchTarget,
            child: Tooltip(
              message: l10n.marketReorder,
              child: const Icon(Icons.drag_handle),
            ),
          ),
        ),
      ),
    );
  }
}

class _Price extends StatelessWidget {
  const _Price({required this.instrument, required this.quote});

  final Instrument? instrument;
  final Quote? quote;

  @override
  Widget build(BuildContext context) {
    final (q, i) = (quote, instrument);
    final style = AppTypography.numeric(context.text.bodyLarge!);
    if (q == null || i == null) {
      return Text(
        '—',
        semanticsLabel: context.l10n.marketNoPrice,
        style: style,
      );
    }
    return Text(formatTicks(q.last, i.priceScale), style: style);
  }
}

class _Change extends StatelessWidget {
  const _Change({required this.quote});

  final Quote? quote;

  @override
  Widget build(BuildContext context) {
    final q = quote;
    if (q == null) return const SizedBox.shrink();
    final trading = context.tradingColors;
    final color = q.changeBp > 0
        ? trading.bullish
        : (q.changeBp < 0 ? trading.bearish : trading.neutral);
    return Text(
      formatChangeBp(q.changeBp),
      style: AppTypography.numeric(
        context.text.bodySmall!.copyWith(color: color),
      ),
    );
  }
}
