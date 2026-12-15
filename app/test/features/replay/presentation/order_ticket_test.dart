import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import 'package:sandchart_mobile/features/replay/domain/entities/replay_command.dart';
import 'package:sandchart_mobile/features/replay/domain/entities/replay_snapshot.dart';
import 'package:sandchart_mobile/features/replay/domain/entities/replay_trading.dart';
import 'package:sandchart_mobile/features/replay/presentation/bloc/replay_bloc.dart';
import 'package:sandchart_mobile/features/replay/presentation/widgets/order_ticket_sheet.dart';
import 'package:sandchart_mobile/features/replay/presentation/widgets/replay_trade_panel.dart';

import '../../../helpers/pump_app.dart';
import '../helpers.dart';

class _MockReplayBloc extends MockBloc<ReplayEvent, ReplayState>
    implements ReplayBloc;

const _long = ReplayPosition(
  side: TradeSide.long,
  qty: 10,
  avgEntry: 100,
  stop: 90,
  take: 120,
  risk: 100,
  unrealized: 20,
);

TicketDraft _draft({
  ReplaySnapshot? session,
  OrderSide side = OrderSide.buy,
  OrderType type = OrderType.market,
  String price = '',
  String qty = '0.10',
  String stop = '0.90',
  String take = '1.20',
}) => TicketDraft(
  // Price scale 2: a close of 100 ticks is 1.00; qty scale 0 here.
  session: session ?? snapshot(),
  close: 100,
  side: side,
  type: type,
  price: price,
  qty: qty,
  stop: stop,
  take: take,
);

void main() {
  group('ticket checks', () {
    test('a valid market buy while flat carries its levels', () {
      final d = _draft(qty: '10');
      expect(d.problem, isNull);
      expect(
        d.order,
        const PlaceOrder(
          side: OrderSide.buy,
          type: OrderType.market,
          qty: 10,
          stop: 90,
          take: 120,
        ),
      );
      expect(d.cost, BigInt.from(1000));
      // (100 - 90) × 10 = 100 quote ticks.
      expect(d.risk, 100);
    });

    test('a limit uses its own price', () {
      final d = _draft(
        type: OrderType.limit,
        price: '0.95',
        qty: '1',
        stop: '0.80',
        take: '',
      );
      expect(d.order!.price, 95);
      expect(d.order!.take, isNull);
    });

    test('decimals beyond the scale and zero are refused', () {
      expect(_draft(qty: '1.5').problem, TicketProblem.qty);
      expect(_draft(qty: '0').problem, TicketProblem.qty);
      expect(
        _draft(type: OrderType.limit, price: '1.001', qty: '1').problem,
        TicketProblem.price,
      );
    });

    test('stop and take must be on their sides', () {
      expect(_draft(qty: '1', stop: '1.10').problem, TicketProblem.stop);
      expect(_draft(qty: '1', stop: '').problem, TicketProblem.stop);
      expect(_draft(qty: '1', take: '0.95').problem, TicketProblem.take);
      expect(
        _draft(
          side: OrderSide.sell,
          qty: '1',
          stop: '1.10',
          take: '0.80',
        ).problem,
        isNull,
      );
    });

    test('the cost must fit the free funds', () {
      // 10 001 × 100 is above the 1 000 000 ticks free.
      expect(_draft(qty: '10001').problem, TicketProblem.funds);
    });

    test('a reduce has no levels and stays within the position', () {
      final s = snapshot(position: _long);
      final d = _draft(
        session: s,
        side: OrderSide.sell,
        qty: '10',
        stop: '',
        take: '',
      );
      expect(d.reduces, isTrue);
      expect(d.problem, isNull);
      expect(d.order!.stop, isNull);
      expect(
        _draft(session: s, side: OrderSide.sell, qty: '11').problem,
        TicketProblem.position,
      );
    });

    test('adding to a position needs no stop', () {
      final s = snapshot(position: _long);
      final d = _draft(session: s, qty: '1', stop: '', take: '');
      expect(d.opens, isFalse);
      expect(d.problem, isNull);
    });
  });

  group('ticket sheet', () {
    testWidgets('fills defaults and pops with the order', (tester) async {
      PlaceOrder? popped;
      await tester.pumpThemed(
        Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () async {
                  popped = await showModalBottomSheet<PlaceOrder>(
                    context: context,
                    isScrollControlled: true,
                    builder: (_) => OrderTicketSheet(
                      session: snapshot(),
                      close: 10000,
                      side: OrderSide.buy,
                    ),
                  );
                },
                child: const Text('open'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(find.text('98.50'), findsOneWidget); // stop 1.5 % below 100.00
      expect(find.text('103.00'), findsOneWidget); // take 2R above
      await tester.tap(find.byKey(const ValueKey('ticket-submit')));
      await tester.pumpAndSettle();
      expect(popped!.side, OrderSide.buy);
      expect((popped!.stop, popped!.take), (9850, 10300));
      // 1 % of 1 000 000 over 150 ticks of risk.
      expect(popped!.qty, 66);
    });

    testWidgets('a bad stop disables the order', (tester) async {
      await tester.pumpThemed(
        Scaffold(
          body: OrderTicketSheet(
            session: snapshot(),
            close: 10000,
            side: OrderSide.buy,
          ),
        ),
      );
      await tester.enterText(find.byKey(const ValueKey('ticket-stop')), '200');
      await tester.pump();
      expect(
        find.text('The stop must be on the losing side of the entry'),
        findsOneWidget,
      );
      final submit = tester.widget<FilledButton>(
        find.byKey(const ValueKey('ticket-submit')),
      );
      expect(submit.onPressed, isNull);
    });
  });

  group('trade panel', () {
    late _MockReplayBloc bloc;

    setUpAll(() => registerFallbackValue(const ReplayPaused()));

    setUp(() => bloc = _MockReplayBloc());

    Future<void> pump(
      WidgetTester tester,
      ReplayState state, {
      double textScale = 1,
    }) async {
      when(() => bloc.state).thenReturn(state);
      await tester.pumpThemed(
        MediaQuery.withClampedTextScaling(
          minScaleFactor: textScale,
          maxScaleFactor: textScale,
          child: Scaffold(
            body: BlocProvider<ReplayBloc>.value(
              value: bloc,
              child: const ReplayTradePanel(),
            ),
          ),
        ),
      );
    }

    ReplayState stateOf(ReplaySnapshot s) => ReplayState(
      status: ReplayStatus.ready,
      instrument: btcInstrument,
      session: s,
      bars: s.bars,
      trades: s.trades,
    );

    testWidgets('moving the stop sends a protect command', (tester) async {
      await pump(
        tester,
        stateOf(
          snapshot(
            position: _long,
            trades: const [openTrade],
            accountLocked: true,
          ),
        ),
      );
      await tester.enterText(
        find.byKey(const ValueKey('position-stop')),
        '0.95',
      );
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('position-update')));
      final event =
          verify(() => bloc.add(captureAny())).captured.single
              as ReplayCommandSent;
      expect(event.command, const ProtectPosition(stop: 95));
    });

    testWidgets('clearing the take removes it', (tester) async {
      await pump(
        tester,
        stateOf(
          snapshot(
            position: _long,
            trades: const [openTrade],
            accountLocked: true,
          ),
        ),
      );
      await tester.enterText(find.byKey(const ValueKey('position-take')), '');
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('position-update')));
      final event =
          verify(() => bloc.add(captureAny())).captured.single
              as ReplayCommandSent;
      expect(event.command, const ProtectPosition(removeTake: true));
    });

    testWidgets('a pending order can be cancelled', (tester) async {
      await pump(
        tester,
        stateOf(
          snapshot(
            accountLocked: true,
            orders: const [
              ReplayOrder(
                id: 3,
                side: OrderSide.buy,
                qty: 2,
                price: 95,
                placed: t0,
              ),
            ],
          ),
        ),
      );
      await tester.tap(find.byKey(const ValueKey('order-cancel-3')));
      final event =
          verify(() => bloc.add(captureAny())).captured.single
              as ReplayCommandSent;
      expect(event.command, const CancelOrder(3));
    });

    testWidgets('the account can change before the first order', (
      tester,
    ) async {
      await pump(tester, stateOf(snapshot()));
      await tester.enterText(
        find.byKey(const ValueKey('account-balance')),
        '500',
      );
      await tester.enterText(find.byKey(const ValueKey('account-fee')), '0.05');
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('account-save')));
      final event =
          verify(() => bloc.add(captureAny())).captured.single
              as ReplayAccountChanged;
      expect((event.balance, event.feePpm), (50000, 500));
    });

    testWidgets('results list the stats and every trade', (tester) async {
      await pump(
        tester,
        stateOf(
          snapshot(
            accountLocked: true,
            trades: const [closedTrade],
            stats: const ReplayStats(
              count: 1,
              wins: 1,
              winRate: 1,
              totalR: 2,
              averageR: 2,
              netPnl: 200,
              returnPct: 0.02,
              balance: 1000200,
            ),
          ),
        ),
      );
      expect(find.text('100.00%'), findsOneWidget);
      expect(find.text('+2.00R'), findsWidgets);
      expect(find.text('#1 Long · take'), findsOneWidget);
      expect(find.textContaining('1.00 → 1.20'), findsOneWidget);
    });

    testWidgets('lays out at text scale 2', (tester) async {
      await pump(
        tester,
        stateOf(
          snapshot(
            position: _long,
            trades: const [closedTrade, openTrade],
            accountLocked: true,
          ),
        ),
        textScale: 2,
      );
      expect(tester.takeException(), isNull);
    });
  });
}
