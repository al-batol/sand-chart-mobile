import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sandchart_chart/sandchart_chart.dart';

import 'package:sandchart_mobile/core/theme/theme_context.dart';
import 'package:sandchart_mobile/core/theme/tokens.dart';
import 'package:sandchart_mobile/core/theme/typography.dart';
import 'package:sandchart_mobile/features/replay/domain/entities/replay_trading.dart';
import 'package:sandchart_mobile/features/replay/presentation/bloc/replay_bloc.dart';
import 'package:sandchart_mobile/l10n/l10n.dart';

/// One line over the controls: the replay's time, then the open position
/// (side, size, entry, P&L and R so far) or the results so far.
class ReplayStatusLine extends StatelessWidget {
  const ReplayStatusLine({this.onTap, super.key});

  /// Opens the position and results.
  final VoidCallback? onTap;

  /// A signed amount of quote ticks: `+12.30` / `-4.00`.
  static String signed(int ticks, int scale) =>
      '${ticks > 0 ? '+' : ''}${formatTicks(ticks, scale)}';

  static String r(double r) => '${r > 0 ? '+' : ''}${r.toStringAsFixed(2)}R';

  @override
  Widget build(BuildContext context) => BlocBuilder<ReplayBloc, ReplayState>(
    buildWhen: (a, b) => a.session != b.session || a.openTrade != b.openTrade,
    builder: (context, state) {
      final s = state.session;
      if (s == null) return const SizedBox.shrink();
      final l10n = context.l10n;
      final price = s.instrument.priceScale;
      final qty = s.instrument.qtyScale;
      final numeric = AppTypography.numeric(context.text.labelMedium!);
      final t = context.tradingColors;
      final time = formatCrosshairTime(
        s.cut - s.base.approxMs,
        s.timeframe.approxMs,
      );
      final p = s.position;
      final open = state.openTrade;
      final Widget detail;
      if (p != null) {
        final pnl = open?.pnl ?? p.unrealized;
        final colour = pnl >= 0 ? t.bullish : t.bearish;
        detail = Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: p.side == TradeSide.long
                    ? l10n.replayLong
                    : l10n.replayShort,
                style: TextStyle(
                  color: p.side == TradeSide.long ? t.bullish : t.bearish,
                ),
              ),
              TextSpan(
                text:
                    ' ${formatTicks(p.qty, qty)} @ ${formatTicks(p.avgEntry, price)}  ',
              ),
              TextSpan(
                text: '${signed(pnl, price)} ${open == null ? '' : r(open.r)}',
                style: TextStyle(color: colour),
              ),
            ],
          ),
          style: numeric,
          overflow: TextOverflow.ellipsis,
        );
      } else {
        final st = s.stats;
        detail = Text(
          l10n.replayResultsLine(
            st.count,
            (st.winRate * 100).round(),
            r(st.totalR),
            signed(st.netPnl, price),
          ),
          style: numeric,
          overflow: TextOverflow.ellipsis,
        );
      }
      return InkWell(
        key: const ValueKey('replay-status'),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: Spacing.md,
            vertical: Spacing.xs,
          ),
          child: Row(
            children: [
              Flexible(
                child: Text(
                  time,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: numeric.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ),
              Gap.md,
              Expanded(flex: 2, child: detail),
              if (onTap != null)
                Icon(
                  Icons.expand_less,
                  size: Sizes.iconMd,
                  color: context.colors.onSurfaceVariant,
                ),
            ],
          ),
        ),
      );
    },
  );
}
