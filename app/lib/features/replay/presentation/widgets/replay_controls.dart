import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'package:sandchart_mobile/core/theme/theme_context.dart';
import 'package:sandchart_mobile/core/theme/tokens.dart';
import 'package:sandchart_mobile/features/replay/domain/entities/order_sizing.dart';
import 'package:sandchart_mobile/features/replay/domain/entities/replay_command.dart';
import 'package:sandchart_mobile/features/replay/domain/entities/replay_trading.dart';
import 'package:sandchart_mobile/features/replay/presentation/bloc/replay_bloc.dart';
import 'package:sandchart_mobile/l10n/l10n.dart';

/// Opens the order ticket for a side; `null` hides the long-press ticket.
typedef OpenTicket = void Function(BuildContext context, OrderSide side);

/// The bar under the chart while a session runs: play, step, speed and skip
/// to the trade's exit, then quick buy, sell and close. A quick order is a
/// market order with the default stop and take (1.5 % away, 2R) sized to
/// risk 1 % of the balance, within the free funds.
class ReplayControls extends StatelessWidget {
  const ReplayControls({this.onTicket, super.key});

  final OpenTicket? onTicket;

  /// The quick market order of [side] at the bar on screen, or `null` when
  /// nothing can be bought.
  static PlaceOrder? quickOrder(ReplayState state, OrderSide side) {
    final s = state.session;
    final close = state.lastClose;
    if (s == null || close == null || close <= 0) return null;
    final levels = OrderSizing.defaultLevels(side.opens, close);
    final position = s.position;
    if (position != null && position.side != side.opens) {
      // Against the position: reduce it by its whole quantity.
      return PlaceOrder(side: side, type: OrderType.market, qty: position.qty);
    }
    final want = OrderSizing.defaultQty(
      balance: s.balance,
      entry: close,
      stop: levels.stop,
      qtyScale: s.instrument.qtyScale,
    );
    final can = OrderSizing.affordableQty(
      free: s.free,
      price: close,
      feePpm: s.feePpm,
      qtyScale: s.instrument.qtyScale,
    );
    final qty = want < can ? want : can;
    if (qty < 1) return null;
    final flat = position == null;
    return PlaceOrder(
      side: side,
      type: OrderType.market,
      qty: qty,
      stop: flat ? levels.stop : null,
      take: flat ? levels.take : null,
    );
  }

  @override
  Widget build(BuildContext context) => BlocBuilder<ReplayBloc, ReplayState>(
    buildWhen: (a, b) =>
        a.playing != b.playing ||
        a.speed != b.speed ||
        a.busy != b.busy ||
        a.canStep != b.canStep ||
        a.canTrade != b.canTrade ||
        a.session?.position != b.session?.position ||
        a.openTrade != b.openTrade ||
        a.session?.orders != b.session?.orders ||
        a.lastClose != b.lastClose,
    builder: (context, state) {
      final l10n = context.l10n;
      final bloc = context.read<ReplayBloc>();
      final trading = state.canTrade && !state.busy;
      final steps = state.canStep;
      final waiting =
          state.openTrade != null ||
          (state.session?.orders.isNotEmpty ?? false);
      Widget side(OrderSide s) {
        final order = trading ? quickOrder(state, s) : null;
        final buy = s == OrderSide.buy;
        final colour = buy
            ? context.tradingColors.bullish
            : context.tradingColors.bearish;
        return GestureDetector(
          onLongPress: trading && onTicket != null
              ? () => onTicket!(context, s)
              : null,
          child: FilledButton(
            key: ValueKey(buy ? 'replay-buy' : 'replay-sell'),
            style: FilledButton.styleFrom(
              backgroundColor: colour,
              foregroundColor: context.colors.surface,
            ),
            onPressed: order == null
                ? null
                : () => bloc.add(ReplayCommandSent(order)),
            child: Text(buy ? l10n.replayBuy : l10n.replaySell),
          ),
        );
      }

      return Material(
        color: context.colors.surfaceContainer,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: Spacing.sm,
            vertical: Spacing.xs,
          ),
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: Spacing.sm,
            runSpacing: Spacing.xs,
            children: [
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  IconButton.filledTonal(
                    key: const ValueKey('replay-play'),
                    tooltip: state.playing ? l10n.replayPause : l10n.replayPlay,
                    icon: Icon(state.playing ? Icons.pause : Icons.play_arrow),
                    onPressed: steps || state.playing
                        ? () => bloc.add(const ReplayPlayToggled())
                        : null,
                  ),
                  IconButton(
                    key: const ValueKey('replay-step'),
                    tooltip: l10n.replayStep,
                    icon: const Icon(Icons.skip_next),
                    onPressed: steps && !state.busy
                        ? () => bloc.add(const ReplayStepped())
                        : null,
                  ),
                  TextButton(
                    key: const ValueKey('replay-speed'),
                    onPressed: () =>
                        bloc.add(ReplaySpeedChanged(_next(state.speed))),
                    child: Text(
                      l10n.replaySpeed(state.speed),
                      semanticsLabel: l10n.replaySpeedLabel(state.speed),
                    ),
                  ),
                  IconButton(
                    key: const ValueKey('replay-skip'),
                    tooltip: l10n.replaySkipToExit,
                    icon: const Icon(Icons.fast_forward),
                    onPressed: steps && waiting && !state.busy
                        ? () => bloc.add(const ReplaySkippedToExit())
                        : null,
                  ),
                ],
              ),
              Wrap(
                spacing: Spacing.sm,
                runSpacing: Spacing.xs,
                children: [
                  side(OrderSide.buy),
                  side(OrderSide.sell),
                  if (onTicket != null)
                    IconButton(
                      key: const ValueKey('replay-ticket'),
                      tooltip: l10n.replayOrderTicket,
                      icon: const Icon(Icons.tune),
                      onPressed: trading
                          ? () => onTicket!(context, OrderSide.buy)
                          : null,
                    ),
                  if (state.session?.position != null) ...[
                    OutlinedButton(
                      key: const ValueKey('replay-close'),
                      onPressed: trading
                          ? () => bloc.add(
                              const ReplayCommandSent(ClosePosition()),
                            )
                          : null,
                      child: Text(l10n.replayClosePosition),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      );
    },
  );

  static int _next(int speed) {
    final i = replaySpeeds.indexOf(speed);
    return replaySpeeds[(i + 1) % replaySpeeds.length];
  }
}
