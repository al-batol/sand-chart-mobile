import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sandchart_chart/sandchart_chart.dart';

import 'package:sandchart_mobile/core/theme/theme_context.dart';
import 'package:sandchart_mobile/core/theme/tokens.dart';
import 'package:sandchart_mobile/core/theme/typography.dart';
import 'package:sandchart_mobile/features/chart/presentation/widgets/price_level.dart';
import 'package:sandchart_mobile/features/replay/domain/entities/order_sizing.dart';
import 'package:sandchart_mobile/features/replay/domain/entities/replay_command.dart';
import 'package:sandchart_mobile/features/replay/domain/entities/replay_snapshot.dart';
import 'package:sandchart_mobile/features/replay/domain/entities/replay_trading.dart';
import 'package:sandchart_mobile/features/replay/presentation/bloc/replay_bloc.dart';
import 'package:sandchart_mobile/l10n/l10n.dart';

/// Why the ticket cannot place its order yet.
enum TicketProblem { price, qty, stop, take, funds, position }

/// The order ticket's inputs, checked as the engine checks them: exact
/// decimals, a stop on the losing side and a take on the winning side of the
/// entry, the cost within the free funds, a reduce within the position.
class TicketDraft {
  const TicketDraft({
    required this.session,
    required this.close,
    required this.side,
    required this.type,
    required this.price,
    required this.qty,
    required this.stop,
    required this.take,
  });

  final ReplaySnapshot session;

  /// Close of the bar on screen: where a market order fills.
  final int close;
  final OrderSide side;
  final OrderType type;
  final String price;
  final String qty;
  final String stop;
  final String take;

  int get _ps => session.instrument.priceScale;
  int get _qs => session.instrument.qtyScale;

  /// The order opens a position (flat): it takes a stop and a take.
  bool get opens => session.position == null;

  /// The order reduces the open position.
  bool get reduces =>
      session.position != null && session.position!.side != side.opens;

  int? get entry => type == OrderType.market ? close : parseTicks(price, _ps);
  int? get qtyTicks => parseTicks(qty, _qs);
  int? get stopTicks => stop.trim().isEmpty ? null : parseTicks(stop, _ps);
  int? get takeTicks => take.trim().isEmpty ? null : parseTicks(take, _ps);

  /// What the order ties up with its fee, or `null` while the input is bad.
  BigInt? get cost {
    final e = entry;
    final q = qtyTicks;
    if (e == null || q == null || reduces) return null;
    return OrderSizing.orderCost(
      qty: q,
      price: e,
      feePpm: session.feePpm,
      qtyScale: _qs,
    );
  }

  /// Quote ticks lost at the stop (before fees), or `null`.
  int? get risk {
    final e = entry;
    final q = qtyTicks;
    final s = stopTicks;
    if (e == null || q == null || s == null || !opens) return null;
    final v =
        BigInt.from((e - s).abs()) * BigInt.from(q) ~/ BigInt.from(10).pow(_qs);
    return v.isValidInt ? v.toInt() : null;
  }

  TicketProblem? get problem {
    final e = entry;
    if (e == null || e <= 0) return TicketProblem.price;
    final q = qtyTicks;
    if (q == null || q <= 0) return TicketProblem.qty;
    if (opens) {
      final s = stopTicks;
      final long = side.opens == TradeSide.long;
      if (s == null || s <= 0 || (long ? s >= e : s <= e)) {
        return TicketProblem.stop;
      }
      final t = takeTicks;
      if (take.trim().isNotEmpty && (t == null || (long ? t <= e : t >= e))) {
        return TicketProblem.take;
      }
    }
    if (reduces) {
      if (q > session.position!.qty) return TicketProblem.position;
    } else if (cost! > BigInt.from(session.free)) {
      return TicketProblem.funds;
    }
    return null;
  }

  PlaceOrder? get order => problem != null
      ? null
      : PlaceOrder(
          side: side,
          type: type,
          qty: qtyTicks!,
          price: type == OrderType.limit ? entry : null,
          stop: opens ? stopTicks : null,
          take: opens ? takeTicks : null,
        );
}

/// The order ticket: side, market or limit, size (with a share of what the
/// free funds buy), and the stop and take of a new position. Pops with the
/// [PlaceOrder] to send, or `null`.
class OrderTicketSheet extends StatefulWidget {
  const OrderTicketSheet({
    required this.session,
    required this.close,
    required this.side,
    super.key,
  });

  final ReplaySnapshot session;
  final int close;
  final OrderSide side;

  /// Opens the ticket over the replay and sends the order it gives.
  static Future<void> show(BuildContext context, OrderSide side) async {
    final bloc = context.read<ReplayBloc>();
    final state = bloc.state;
    final session = state.session;
    final close = state.lastClose;
    if (session == null || close == null || !state.canTrade) return;
    bloc.add(const ReplayPaused());
    final order = await showModalBottomSheet<PlaceOrder>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) =>
          OrderTicketSheet(session: session, close: close, side: side),
    );
    if (order != null) bloc.add(ReplayCommandSent(order));
  }

  @override
  State<OrderTicketSheet> createState() => _OrderTicketSheetState();
}

class _OrderTicketSheetState extends State<OrderTicketSheet> {
  late OrderSide _side = widget.side;
  OrderType _type = OrderType.market;
  late final TextEditingController _price = TextEditingController(
    text: formatTicks(widget.close, _ps),
  );
  final TextEditingController _qty = TextEditingController();
  final TextEditingController _stop = TextEditingController();
  final TextEditingController _take = TextEditingController();

  int get _ps => widget.session.instrument.priceScale;
  int get _qs => widget.session.instrument.qtyScale;

  TicketDraft get _draft => TicketDraft(
    session: widget.session,
    close: widget.close,
    side: _side,
    type: _type,
    price: _price.text,
    qty: _qty.text,
    stop: _stop.text,
    take: _take.text,
  );

  @override
  void initState() {
    super.initState();
    _defaults();
  }

  /// Default stop, take and size for the side at the entry.
  void _defaults() {
    final draft = _draft;
    final entry = draft.entry ?? widget.close;
    final p = widget.session.position;
    if (draft.reduces) {
      _qty.text = formatTicks(p!.qty, _qs);
      _stop.clear();
      _take.clear();
      return;
    }
    final levels = OrderSizing.defaultLevels(_side.opens, entry);
    if (draft.opens) {
      _stop.text = formatTicks(levels.stop, _ps);
      _take.text = formatTicks(levels.take, _ps);
    }
    final want = OrderSizing.defaultQty(
      balance: widget.session.balance,
      entry: entry,
      stop: draft.opens ? levels.stop : (p?.stop ?? levels.stop),
      qtyScale: _qs,
    );
    final can = _affordable(entry);
    _qty.text = formatTicks(want < can ? want : can, _qs);
  }

  int _affordable(int entry) => OrderSizing.affordableQty(
    free: widget.session.free,
    price: entry,
    feePpm: widget.session.feePpm,
    qtyScale: _qs,
  );

  @override
  void dispose() {
    _price.dispose();
    _qty.dispose();
    _stop.dispose();
    _take.dispose();
    super.dispose();
  }

  String? _error(BuildContext context, TicketProblem? p, TicketProblem field) {
    if (p != field) return null;
    final l10n = context.l10n;
    return switch (p!) {
      TicketProblem.price => l10n.replayTicketBadPrice,
      TicketProblem.qty => l10n.replayTicketBadQty,
      TicketProblem.stop => l10n.replayTicketBadStop,
      TicketProblem.take => l10n.replayTicketBadTake,
      TicketProblem.funds => l10n.replayTicketNoFunds(
        formatTicks(widget.session.free, _ps),
      ),
      TicketProblem.position => l10n.replayTicketAbovePosition(
        formatTicks(widget.session.position!.qty, _qs),
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final draft = _draft;
    final problem = draft.problem;
    final numeric = AppTypography.numeric(context.text.bodyMedium!);
    final instrument = widget.session.instrument;
    final entry = draft.entry;
    final max = entry == null || draft.reduces
        ? (widget.session.position?.qty ?? 0)
        : _affordable(entry);
    final q = draft.qtyTicks ?? 0;
    final share = max <= 0 ? 0.0 : (q / max).clamp(0.0, 1.0);
    const decimal = TextInputType.numberWithOptions(decimal: true);
    return Padding(
      padding: EdgeInsets.only(
        left: Spacing.lg,
        right: Spacing.lg,
        bottom: MediaQuery.viewInsetsOf(context).bottom + Spacing.lg,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.replayTicketTitle(instrument.displayName),
              style: context.text.titleMedium,
            ),
            Gap.md,
            SegmentedButton<OrderSide>(
              segments: [
                ButtonSegment(
                  value: OrderSide.buy,
                  label: Text(l10n.replayBuy),
                ),
                ButtonSegment(
                  value: OrderSide.sell,
                  label: Text(l10n.replaySell),
                ),
              ],
              selected: {_side},
              onSelectionChanged: (s) => setState(() {
                _side = s.single;
                _defaults();
              }),
            ),
            Gap.sm,
            SegmentedButton<OrderType>(
              segments: [
                ButtonSegment(
                  value: OrderType.market,
                  label: Text(l10n.replayMarket),
                ),
                ButtonSegment(
                  value: OrderType.limit,
                  label: Text(l10n.replayLimit),
                ),
              ],
              selected: {_type},
              onSelectionChanged: (s) => setState(() => _type = s.single),
            ),
            Gap.md,
            if (_type == OrderType.limit) ...[
              TextField(
                key: const ValueKey('ticket-price'),
                controller: _price,
                keyboardType: decimal,
                style: numeric,
                decoration: InputDecoration(
                  labelText: l10n.replayTicketPrice(instrument.quote),
                  errorText: _error(context, problem, TicketProblem.price),
                ),
                onChanged: (_) => setState(() {}),
              ),
              Gap.sm,
            ] else
              Text(
                l10n.replayTicketMarketAt(formatTicks(widget.close, _ps)),
                style: context.text.bodySmall,
              ),
            Gap.sm,
            TextField(
              key: const ValueKey('ticket-qty'),
              controller: _qty,
              keyboardType: decimal,
              style: numeric,
              decoration: InputDecoration(
                labelText: l10n.replayTicketQty(instrument.base),
                errorText:
                    _error(context, problem, TicketProblem.qty) ??
                    _error(context, problem, TicketProblem.funds) ??
                    _error(context, problem, TicketProblem.position),
              ),
              onChanged: (_) => setState(() {}),
            ),
            Slider(
              key: const ValueKey('ticket-share'),
              value: share,
              divisions: 20,
              label: '${(share * 100).round()}%',
              onChanged: max <= 0
                  ? null
                  : (v) => setState(
                      () => _qty.text = formatTicks((max * v).floor(), _qs),
                    ),
            ),
            if (draft.opens) ...[
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      key: const ValueKey('ticket-stop'),
                      controller: _stop,
                      keyboardType: decimal,
                      style: numeric,
                      decoration: InputDecoration(
                        labelText: l10n.replayStop,
                        errorText: _error(context, problem, TicketProblem.stop),
                        errorMaxLines: 3,
                      ),
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                  Gap.md,
                  Expanded(
                    child: TextField(
                      key: const ValueKey('ticket-take'),
                      controller: _take,
                      keyboardType: decimal,
                      style: numeric,
                      decoration: InputDecoration(
                        labelText: l10n.replayTake,
                        errorText: _error(context, problem, TicketProblem.take),
                        errorMaxLines: 3,
                      ),
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                ],
              ),
              Gap.sm,
            ],
            _summary(context, draft),
            Gap.md,
            FilledButton(
              key: const ValueKey('ticket-submit'),
              style: FilledButton.styleFrom(
                backgroundColor: _side == OrderSide.buy
                    ? context.tradingColors.bullish
                    : context.tradingColors.bearish,
                foregroundColor: context.colors.surface,
              ),
              onPressed: draft.order == null
                  ? null
                  : () => Navigator.pop(context, draft.order),
              child: Text(
                _side == OrderSide.buy
                    ? l10n.replayTicketPlaceBuy
                    : l10n.replayTicketPlaceSell,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _summary(BuildContext context, TicketDraft draft) {
    final l10n = context.l10n;
    final cost = draft.cost;
    final risk = draft.risk;
    final balance = widget.session.balance;
    final pct = risk == null || balance <= 0 ? null : risk * 100 / balance;
    final lines = [
      if (cost != null && cost.isValidInt)
        l10n.replayTicketCost(
          formatTicks(cost.toInt(), _ps),
          formatTicks(widget.session.free, _ps),
        ),
      if (risk != null && pct != null)
        l10n.replayTicketRisk(formatTicks(risk, _ps), pct.toStringAsFixed(2)),
    ];
    return Text(
      lines.join('\n'),
      style: AppTypography.numeric(context.text.bodySmall!),
    );
  }
}
