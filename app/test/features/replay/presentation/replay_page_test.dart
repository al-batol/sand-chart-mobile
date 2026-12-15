import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import 'package:sandchart_mobile/core/error/failures.dart';
import 'package:sandchart_mobile/features/chart/domain/entities/timeframe.dart';
import 'package:sandchart_mobile/features/replay/domain/entities/replay_command.dart';
import 'package:sandchart_mobile/features/replay/domain/entities/replay_trading.dart';
import 'package:sandchart_mobile/features/replay/presentation/bloc/replay_bloc.dart';
import 'package:sandchart_mobile/features/replay/presentation/pages/replay_page.dart';

import '../../../helpers/pump_app.dart';
import '../helpers.dart';

class _MockReplayBloc extends MockBloc<ReplayEvent, ReplayState>
    implements ReplayBloc;

const _sizes = {
  'phone portrait': Size(390, 844),
  'phone landscape': Size(844, 390),
  'tablet': Size(1024, 1366),
};

const _position = ReplayPosition(
  side: TradeSide.long,
  qty: 10,
  avgEntry: 100,
  stop: 90,
  take: 120,
  risk: 100,
  unrealized: 20,
);

void main() {
  late _MockReplayBloc bloc;

  final picking = ReplayState(
    status: ReplayStatus.picking,
    id: btc,
    instrument: btcInstrument,
    bars: [for (var i = 0; i < 60; i++) bar(i, close: 100 + i)],
    seriesId: 1,
  );

  ReplayState ready({bool withTrade = false}) {
    final s = snapshot(
      current: 40,
      trades: withTrade ? const [closedTrade, openTrade] : const [],
      position: withTrade ? _position : null,
      accountLocked: withTrade,
    );
    return ReplayState(
      status: ReplayStatus.ready,
      id: btc,
      instrument: btcInstrument,
      session: s,
      bars: s.bars,
      trades: s.trades,
      seriesId: 2,
      atHistoryStart: true,
    );
  }

  setUpAll(() => registerFallbackValue(const ReplayPaused()));

  setUp(() => bloc = _MockReplayBloc());

  Future<void> pump(
    WidgetTester tester,
    ReplayState state, {
    Brightness brightness = Brightness.dark,
    Size size = const Size(390, 844),
    double textScale = 1,
  }) async {
    when(() => bloc.state).thenReturn(state);
    await tester.pumpThemed(
      MediaQuery.withClampedTextScaling(
        minScaleFactor: textScale,
        maxScaleFactor: textScale,
        child: BlocProvider<ReplayBloc>.value(
          value: bloc,
          child: const ReplayView(),
        ),
      ),
      brightness: brightness,
      size: size,
    );
    await tester.pump();
  }

  testWidgets('picking offers random and date starts; start here needs a bar', (
    tester,
  ) async {
    await pump(tester, picking);
    expect(
      find.text('Long-press a bar to choose where the replay starts'),
      findsOneWidget,
    );
    final start = tester.widget<ButtonStyleButton>(
      find.byKey(const ValueKey('replay-start-here')),
    );
    expect(start.onPressed, isNull);
    await tester.tap(find.byKey(const ValueKey('replay-random')));
    verify(() => bloc.add(const ReplayStartedAtRandom())).called(1);
  });

  testWidgets('the title names the pair and the timeframe', (tester) async {
    await pump(tester, ready());
    expect(find.text('Replay · BTC/USDT · 1h'), findsOneWidget);
  });

  testWidgets('play, step and speed send their events', (tester) async {
    await pump(tester, ready());
    await tester.tap(find.byKey(const ValueKey('replay-play')));
    verify(() => bloc.add(const ReplayPlayToggled())).called(1);
    await tester.tap(find.byKey(const ValueKey('replay-step')));
    verify(() => bloc.add(const ReplayStepped())).called(1);
    await tester.tap(find.byKey(const ValueKey('replay-speed')));
    final speed =
        verify(() => bloc.add(captureAny())).captured.single
            as ReplaySpeedChanged;
    expect(speed.speed, 2);
  });

  testWidgets('quick buy sends a market order with default levels', (
    tester,
  ) async {
    await pump(tester, ready());
    await tester.tap(find.byKey(const ValueKey('replay-buy')));
    final event =
        verify(() => bloc.add(captureAny())).captured.single
            as ReplayCommandSent;
    final order = event.command as PlaceOrder;
    expect(order.side, OrderSide.buy);
    expect(order.type, OrderType.market);
    // Close 100: stop 1.5 % lower is 98.5 → 2 ticks, take 2R above.
    expect((order.stop, order.take), (98, 104));
    expect(order.qty, greaterThan(0));
  });

  testWidgets('a position shows its P&L and can be closed', (tester) async {
    await pump(tester, ready(withTrade: true));
    expect(find.textContaining('Long'), findsWidgets);
    expect(find.textContaining('+0.20'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('replay-close')));
    verify(() => bloc.add(const ReplayCommandSent(ClosePosition()))).called(1);
  });

  testWidgets('only timeframes built from the base can be picked', (
    tester,
  ) async {
    await pump(tester, ready());
    final chip = tester.widget<ChoiceChip>(find.byKey(const ValueKey('tf-4h')));
    expect(chip.onSelected, isNotNull);
    final lower = tester.widget<ChoiceChip>(
      find.byKey(const ValueKey('tf-15m')),
    );
    expect(lower.onSelected, isNull);
    chip.onSelected!(true);
    final event =
        verify(() => bloc.add(captureAny())).captured.single
            as ReplayTimeframeChanged;
    expect(event.timeframe, Timeframe.h4);
  });

  testWidgets('a refusal is shown in the engine words, once', (tester) async {
    final initial = ready();
    whenListen(
      bloc,
      Stream.value(
        initial.copyWith(
          failure: const InvalidInputFailure('not enough funds'),
          noticeId: 1,
        ),
      ),
      initialState: initial,
    );
    await pump(tester, initial);
    await tester.pump();
    expect(find.text('not enough funds'), findsOneWidget);
    verify(() => bloc.add(const ReplayNoticeDismissed())).called(1);
  });

  testWidgets('leaving with trades asks first', (tester) async {
    await pump(tester, ready(withTrade: true).copyWith(unsaved: true));
    await tester.state<NavigatorState>(find.byType(Navigator)).maybePop();
    await tester.pumpAndSettle();
    expect(find.text('Leave the replay?'), findsOneWidget);
  });

  testWidgets('the leave dialog can share the session first', (tester) async {
    await pump(tester, ready(withTrade: true).copyWith(unsaved: true));
    await tester.state<NavigatorState>(find.byType(Navigator)).maybePop();
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('replay-leave-share')));
    await tester.pumpAndSettle();
    expect(find.text('Leave the replay?'), findsNothing);
    verify(() => bloc.add(const ReplayShareRequested())).called(1);
  });

  testWidgets('a .replay file can be opened while picking', (tester) async {
    await pump(tester, picking);
    expect(find.byKey(const ValueKey('replay-share')), findsNothing);
    await tester.tap(find.byKey(const ValueKey('replay-open-file')));
    await tester.pump();
    verify(() => bloc.add(const ReplayOpenFileRequested())).called(1);
  });

  testWidgets('share anchors the sheet on its button', (tester) async {
    await pump(tester, ready());
    await tester.tap(find.byKey(const ValueKey('replay-share')));
    await tester.pump();
    final event =
        verify(() => bloc.add(captureAny())).captured.single
            as ReplayShareRequested;
    final box = tester.getRect(find.byKey(const ValueKey('replay-share')));
    expect(event.origin, (box.left, box.top, box.width, box.height));
  });

  testWidgets('file buttons wait while a file is busy', (tester) async {
    await pump(tester, ready().copyWith(filing: true));
    for (final key in ['replay-open-file', 'replay-share']) {
      final button = tester.widget<IconButton>(find.byKey(ValueKey(key)));
      expect(button.onPressed, isNull);
    }
  });

  for (final brightness in Brightness.values) {
    for (final MapEntry(key: name, value: size) in _sizes.entries) {
      testWidgets('lays out at text scale 2 on $name, ${brightness.name}', (
        tester,
      ) async {
        await pump(
          tester,
          ready(withTrade: true),
          brightness: brightness,
          size: size,
          textScale: 2,
        );
        expect(tester.takeException(), isNull);
        await pump(
          tester,
          picking,
          brightness: brightness,
          size: size,
          textScale: 2,
        );
        expect(tester.takeException(), isNull);
      });
    }
  }
}
