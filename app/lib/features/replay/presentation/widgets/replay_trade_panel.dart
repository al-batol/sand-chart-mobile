import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sandchart_chart/sandchart_chart.dart';

import 'package:sandchart_mobile/core/theme/theme_context.dart';
import 'package:sandchart_mobile/core/theme/tokens.dart';
import 'package:sandchart_mobile/core/theme/typography.dart';
import 'package:sandchart_mobile/features/chart/presentation/widgets/price_level.dart';
import 'package:sandchart_mobile/features/replay/domain/entities/replay_command.dart';
import 'package:sandchart_mobile/features/replay/domain/entities/replay_snapshot.dart';
import 'package:sandchart_mobile/features/replay/domain/entities/replay_trading.dart';
import 'package:sandchart_mobile/features/replay/presentation/bloc/replay_bloc.dart';
import 'package:sandchart_mobile/features/replay/presentation/widgets/replay_status_line.dart';
import 'package:sandchart_mobile/l10n/l10n.dart';

/// The session's trading and results: the open position with its stop and
/// take, pending limits, the account (before the first order), the
/// statistics and every trade. A bottom sheet on phones, a side pane on
/// tablets.
class ReplayTradePanel extends StatelessWidget {
  const ReplayTradePanel({this.controller, super.key});

  /// The sheet's scroll controller, when shown in a draggable sheet.
  final ScrollController? controller;

  /// Opens the panel as a draggable sheet over the replay.
  static Future<void> show(BuildContext context) {
    final bloc = context.read<ReplayBloc>()..add(const ReplayPaused());
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => BlocProvider.value(
        value: bloc,
        child: DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.6,
          minChildSize: 0.3,
          maxChildSize: 0.95,
          builder: (_, scroll) => ReplayTradePanel(controller: scroll),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => BlocBuilder<ReplayBloc, ReplayState>(
    buildWhen: (a, b) =>
        a.session != b.session ||
        !identical(a.trades, b.trades) ||
        a.busy != b.busy,
    builder: (context, state) {
      final s = state.session;
      if (s == null) return const SizedBox.shrink();
      final l10n = context.l10n;
      return ListView(
        controller: controller,
        padding: const EdgeInsets.symmetric(
          horizontal: Spacing.lg,
          vertical: Spacing.sm,
        ),
        children: [
          if (s.position case final p?) ...[
            _Heading(l10n.replayPosition),
            _PositionEditor(
              key: ValueKey('position-${p.stop}-${p.take}'),
              session: s,
              position: p,
              enabled: state.canTrade && !state.busy,
            ),
            Gap.lg,
          ],
          if (s.orders.isNotEmpty) ...[
            _Heading(l10n.replayPendingOrders),
            for (final o in s.orders)
              _OrderTile(
                order: o,
                session: s,
                enabled: state.canTrade && !state.busy,
              ),
            Gap.lg,
          ],
          if (!s.accountLocked && state.canTrade) ...[
            _Heading(l10n.replayAccount),
            _AccountEditor(
              key: ValueKey('account-${s.balance}-${s.feePpm}'),
              session: s,
            ),
            Gap.lg,
          ],
          _Heading(l10n.replayResults),
          _Stats(session: s),
          Gap.lg,
          if (state.trades.isNotEmpty) ...[
            _Heading(l10n.replayTrades),
            for (final (i, t) in state.trades.indexed.toList().reversed)
              _TradeTile(index: i + 1, trade: t, session: s),
          ] else
            Text(l10n.replayNoTrades, style: context.text.bodySmall),
        ],
      );
    },
  );
}

class _Heading extends StatelessWidget {
  const _Heading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: Spacing.sm),
    child: Text(text, style: context.text.titleSmall),
  );
}

class _PositionEditor extends StatefulWidget {
  const _PositionEditor({
    required this.session,
    required this.position,
    required this.enabled,
    super.key,
  });

  final ReplaySnapshot session;
  final ReplayPosition position;
  final bool enabled;

  @override
  State<_PositionEditor> createState() => _PositionEditorState();
}

class _PositionEditorState extends State<_PositionEditor> {
  int get _ps => widget.session.instrument.priceScale;
  late final TextEditingController _stop = TextEditingController(
    text: formatTicks(widget.position.stop, _ps),
  );
  late final TextEditingController _take = TextEditingController(
    text: widget.position.take == null
        ? ''
        : formatTicks(widget.position.take!, _ps),
  );

  @override
  void dispose() {
    _stop.dispose();
    _take.dispose();
    super.dispose();
  }

  /// The protect command for the fields, or `null` while one is malformed
  /// or nothing changed.
  ProtectPosition? get _command {
    final p = widget.position;
    final stop = parseTicks(_stop.text, _ps);
    if (stop == null || stop <= 0) return null;
    final takeText = _take.text.trim();
    final take = takeText.isEmpty ? null : parseTicks(takeText, _ps);
    if (takeText.isNotEmpty && (take == null || take <= 0)) return null;
    if (stop == p.stop && take == p.take) return null;
    return ProtectPosition(
      stop: stop == p.stop ? null : stop,
      take: take == p.take ? null : take,
      removeTake: take == null && p.take != null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = widget.position;
    final s = widget.session;
    final numeric = AppTypography.numeric(context.text.bodyMedium!);
    final colour = p.side == TradeSide.long
        ? context.tradingColors.bullish
        : context.tradingColors.bearish;
    final command = _command;
    const decimal = TextInputType.numberWithOptions(decimal: true);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: p.side == TradeSide.long
                    ? l10n.replayLong
                    : l10n.replayShort,
                style: TextStyle(color: colour),
              ),
              TextSpan(
                text:
                    ' ${formatTicks(p.qty, s.instrument.qtyScale)} ${s.instrument.base}'
                    ' @ ${formatTicks(p.avgEntry, _ps)}\n'
                    '${l10n.replayUnrealized} ${ReplayStatusLine.signed(p.unrealized, _ps)} ${s.instrument.quote}',
              ),
            ],
          ),
          style: numeric,
        ),
        Gap.sm,
        Row(
          children: [
            Expanded(
              child: TextField(
                key: const ValueKey('position-stop'),
                controller: _stop,
                enabled: widget.enabled,
                keyboardType: decimal,
                style: numeric,
                decoration: InputDecoration(labelText: l10n.replayStop),
                onChanged: (_) => setState(() {}),
              ),
            ),
            Gap.md,
            Expanded(
              child: TextField(
                key: const ValueKey('position-take'),
                controller: _take,
                enabled: widget.enabled,
                keyboardType: decimal,
                style: numeric,
                decoration: InputDecoration(
                  labelText: l10n.replayTake,
                  helperText: l10n.replayTakeEmptyHint,
                  helperMaxLines: 2,
                ),
                onChanged: (_) => setState(() {}),
              ),
            ),
          ],
        ),
        Gap.sm,
        Wrap(
          spacing: Spacing.sm,
          runSpacing: Spacing.xs,
          children: [
            FilledButton.tonal(
              key: const ValueKey('position-update'),
              onPressed: widget.enabled && command != null
                  ? () => context.read<ReplayBloc>().add(
                      ReplayCommandSent(command),
                    )
                  : null,
              child: Text(l10n.replayUpdateLevels),
            ),
            OutlinedButton(
              key: const ValueKey('position-close'),
              onPressed: widget.enabled
                  ? () => context.read<ReplayBloc>().add(
                      const ReplayCommandSent(ClosePosition()),
                    )
                  : null,
              child: Text(l10n.replayClosePosition),
            ),
          ],
        ),
      ],
    );
  }
}

class _OrderTile extends StatelessWidget {
  const _OrderTile({
    required this.order,
    required this.session,
    required this.enabled,
  });

  final ReplayOrder order;
  final ReplaySnapshot session;
  final bool enabled;

  Future<void> _modify(BuildContext context) async {
    final bloc = context.read<ReplayBloc>();
    final ps = session.instrument.priceScale;
    final qs = session.instrument.qtyScale;
    final price = TextEditingController(text: formatTicks(order.price, ps));
    final qty = TextEditingController(text: formatTicks(order.qty, qs));
    final l10n = context.l10n;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.replayModifyOrder(order.id)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              key: const ValueKey('modify-price'),
              controller: price,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                labelText: l10n.replayTicketPrice(session.instrument.quote),
              ),
            ),
            TextField(
              key: const ValueKey('modify-qty'),
              controller: qty,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                labelText: l10n.replayTicketQty(session.instrument.base),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.replayStay),
          ),
          TextButton(
            key: const ValueKey('modify-save'),
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.replayUpdateLevels),
          ),
        ],
      ),
    );
    final p = parseTicks(price.text, ps);
    final q = parseTicks(qty.text, qs);
    price.dispose();
    qty.dispose();
    if (ok != true || p == null || q == null || p <= 0 || q <= 0) return;
    if (p == order.price && q == order.qty) return;
    bloc.add(
      ReplayCommandSent(
        ModifyOrder(
          order.id,
          price: p == order.price ? null : p,
          qty: q == order.qty ? null : q,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final ps = session.instrument.priceScale;
    final qs = session.instrument.qtyScale;
    final buy = order.side == OrderSide.buy;
    return ListTile(
      key: ValueKey('order-${order.id}'),
      contentPadding: EdgeInsets.zero,
      title: Text(
        '#${order.id} ${buy ? l10n.replayBuy : l10n.replaySell} '
        '${formatTicks(order.qty, qs)} @ ${formatTicks(order.price, ps)}',
        style: AppTypography.numeric(context.text.bodyMedium!).copyWith(
          color: buy
              ? context.tradingColors.bullish
              : context.tradingColors.bearish,
        ),
      ),
      onTap: enabled ? () => _modify(context) : null,
      trailing: IconButton(
        key: ValueKey('order-cancel-${order.id}'),
        tooltip: l10n.replayCancelOrder,
        icon: const Icon(Icons.close),
        onPressed: enabled
            ? () => context.read<ReplayBloc>().add(
                ReplayCommandSent(CancelOrder(order.id)),
              )
            : null,
      ),
    );
  }
}

class _AccountEditor extends StatefulWidget {
  const _AccountEditor({required this.session, super.key});

  final ReplaySnapshot session;

  @override
  State<_AccountEditor> createState() => _AccountEditorState();
}

class _AccountEditorState extends State<_AccountEditor> {
  int get _ps => widget.session.instrument.priceScale;
  late final TextEditingController _balance = TextEditingController(
    text: formatTicks(widget.session.balance, _ps),
  );

  /// The fee in percent with 4 decimals (ppm / 10 000).
  late final TextEditingController _fee = TextEditingController(
    text: formatTicks(widget.session.feePpm, 4),
  );

  @override
  void dispose() {
    _balance.dispose();
    _fee.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final balance = parseTicks(_balance.text, _ps);
    final fee = parseTicks(_fee.text, 4);
    final valid =
        balance != null &&
        balance > 0 &&
        fee != null &&
        fee >= 0 &&
        fee <= 100000;
    final changed =
        balance != widget.session.balance || fee != widget.session.feePpm;
    const decimal = TextInputType.numberWithOptions(decimal: true);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: TextField(
                key: const ValueKey('account-balance'),
                controller: _balance,
                keyboardType: decimal,
                decoration: InputDecoration(
                  labelText: l10n.replayBalance(
                    widget.session.instrument.quote,
                  ),
                ),
                onChanged: (_) => setState(() {}),
              ),
            ),
            Gap.md,
            Expanded(
              child: TextField(
                key: const ValueKey('account-fee'),
                controller: _fee,
                keyboardType: decimal,
                decoration: InputDecoration(labelText: l10n.replayFeePercent),
                onChanged: (_) => setState(() {}),
              ),
            ),
          ],
        ),
        Gap.sm,
        Text(l10n.replayAccountHint, style: context.text.bodySmall),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton(
            key: const ValueKey('account-save'),
            onPressed: valid && changed
                ? () => context.read<ReplayBloc>().add(
                    ReplayAccountChanged(balance: balance, feePpm: fee),
                  )
                : null,
            child: Text(l10n.replayUpdateLevels),
          ),
        ),
      ],
    );
  }
}

class _Stats extends StatelessWidget {
  const _Stats({required this.session});

  final ReplaySnapshot session;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final st = session.stats;
    final ps = session.instrument.priceScale;
    String r(double v) => ReplayStatusLine.r(v);
    String pct(double v) => '${v.toStringAsFixed(2)}%';
    final rows = <(String, String)>[
      (l10n.replayStatTrades, '${st.count} (${st.wins}/${st.losses})'),
      (l10n.replayStatWinRate, pct(st.winRate * 100)),
      (l10n.replayStatTotalR, r(st.totalR)),
      (l10n.replayStatAverageR, r(st.averageR)),
      (l10n.replayStatProfitFactor, st.profitFactor?.toStringAsFixed(2) ?? '—'),
      (l10n.replayStatMaxDrawdownR, r(-st.maxDrawdownR)),
      (l10n.replayStatLosingStreak, '${st.longestLosingStreak}'),
      (l10n.replayStatNetPnl, ReplayStatusLine.signed(st.netPnl, ps)),
      (l10n.replayStatFees, formatTicks(st.fees, ps)),
      (l10n.replayStatReturn, pct(st.returnPct)),
      (l10n.replayStatBalance, formatTicks(st.balance, ps)),
      (
        l10n.replayStatMaxDrawdown,
        '${formatTicks(st.maxDrawdown, ps)} (${pct(st.maxDrawdownPct)})',
      ),
    ];
    final numeric = AppTypography.numeric(context.text.bodyMedium!);
    return Wrap(
      spacing: Spacing.lg,
      runSpacing: Spacing.sm,
      children: [
        for (final (label, value) in rows)
          ConstrainedBox(
            constraints: const BoxConstraints(
              minWidth: Sizes.railExtendedWidth / 2,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: context.text.labelSmall),
                Text(value, style: numeric),
              ],
            ),
          ),
      ],
    );
  }
}

class _TradeTile extends StatelessWidget {
  const _TradeTile({
    required this.index,
    required this.trade,
    required this.session,
  });

  final int index;
  final ReplayTrade trade;
  final ReplaySnapshot session;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final t = trade;
    final ps = session.instrument.priceScale;
    final win = t.pnl >= 0;
    final colour = win
        ? context.tradingColors.bullish
        : context.tradingColors.bearish;
    final exit = switch (t.exit) {
      TradeExit.take => l10n.replayExitTake,
      TradeExit.stop => l10n.replayExitStop,
      TradeExit.manual => l10n.replayExitManual,
      TradeExit.open => l10n.replayExitOpen,
      TradeExit.unfinished => l10n.replayExitUnfinished,
    };
    final side = t.side == TradeSide.long ? l10n.replayLong : l10n.replayShort;
    final prices = t.exitPrice == null
        ? formatTicks(t.entryPrice, ps)
        : '${formatTicks(t.entryPrice, ps)} → ${formatTicks(t.exitPrice!, ps)}';
    final numeric = AppTypography.numeric(context.text.bodyMedium!);
    return ListTile(
      key: ValueKey('trade-$index'),
      contentPadding: EdgeInsets.zero,
      title: Text(
        '#$index $side · $exit${t.ambiguous ? ' *' : ''}',
        style: context.text.bodyMedium,
      ),
      subtitle: Text(
        '$prices · ${formatCrosshairTime(t.entryTime, session.timeframe.approxMs)}',
        style: AppTypography.numeric(context.text.bodySmall!),
      ),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(ReplayStatusLine.r(t.r), style: numeric.copyWith(color: colour)),
          Text(
            ReplayStatusLine.signed(t.pnl, ps),
            style: AppTypography.numeric(context.text.bodySmall!),
          ),
        ],
      ),
    );
  }
}
