import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import 'package:sandchart_mobile/core/error/failures.dart';
import 'package:sandchart_mobile/features/chart/domain/entities/instrument.dart';
import 'package:sandchart_mobile/features/market/presentation/cubit/watchlist_cubit.dart';
import 'package:sandchart_mobile/features/market/presentation/widgets/watchlist_pane.dart';

import '../../../helpers/pump_app.dart';
import '../fixtures.dart';

class _MockWatchlistCubit extends MockCubit<WatchlistState>
    implements WatchlistCubit;

void main() {
  late _MockWatchlistCubit cubit;
  final selectedIds = <InstrumentId>[];

  final ready = WatchlistState(
    status: WatchlistStatus.ready,
    items: const [btcItem, ethItem, solItem],
    quotes: {btcId: btcQuote, ethId: ethQuote},
  );

  setUpAll(() => registerFallbackValue(btcId));

  setUp(() {
    cubit = _MockWatchlistCubit();
    selectedIds.clear();
    when(() => cubit.load()).thenAnswer((_) async {});
    when(() => cubit.remove(any())).thenAnswer((_) async {});
    when(() => cubit.move(any(), any())).thenAnswer((_) async {});
  });

  Widget pane({InstrumentId? selected}) => BlocProvider<WatchlistCubit>.value(
    value: cubit,
    child: Scaffold(
      body: WatchlistPane(onSelect: selectedIds.add, selected: selected),
    ),
  );

  for (final brightness in Brightness.values) {
    testWidgets('shows prices and 24 h changes (${brightness.name})', (
      tester,
    ) async {
      when(() => cubit.state).thenReturn(ready);
      await tester.pumpThemed(pane(), brightness: brightness);
      expect(find.text('42500.12'), findsOneWidget);
      expect(find.text('+1.84%'), findsOneWidget);
      expect(find.text('2250.00'), findsOneWidget);
      expect(find.text('-0.05%'), findsOneWidget);
      // SOL is not synced: symbol and source, no price.
      expect(find.text('SOLUSDT'), findsOneWidget);
      expect(find.text('—'), findsOneWidget);
    });
  }

  testWidgets('polls quotes while visible', (tester) async {
    when(() => cubit.state).thenReturn(ready);
    await tester.pumpThemed(pane());
    verify(() => cubit.startQuotePolling()).called(1);
    await tester.pumpWidget(const SizedBox());
    verify(() => cubit.stopQuotePolling()).called(1);
  });

  testWidgets('loads on first show', (tester) async {
    when(() => cubit.state).thenReturn(const WatchlistState());
    await tester.pumpThemed(pane());
    verify(() => cubit.load()).called(1);
  });

  testWidgets('tapping a row selects its pair', (tester) async {
    when(() => cubit.state).thenReturn(ready);
    await tester.pumpThemed(pane(selected: ethId));
    await tester.tap(find.text('ETHUSDT'));
    expect(selectedIds, [ethId]);
    final tile = tester.widget<ListTile>(
      find.ancestor(of: find.text('ETHUSDT'), matching: find.byType(ListTile)),
    );
    expect(tile.selected, isTrue);
  });

  testWidgets('swiping a row removes the pair', (tester) async {
    when(() => cubit.state).thenReturn(ready);
    await tester.pumpThemed(pane());
    await tester.drag(find.text('BTCUSDT'), const Offset(-500, 0));
    await tester.pumpAndSettle();
    verify(() => cubit.remove(btcId)).called(1);
  });

  testWidgets('empty list offers to add pairs', (tester) async {
    when(() => cubit.state)
        .thenReturn(const WatchlistState(status: WatchlistStatus.ready));
    await tester.pumpThemed(pane());
    expect(find.text('Your watchlist is empty'), findsOneWidget);
    expect(find.text('Add pairs'), findsOneWidget);
  });

  testWidgets('a failed load offers a retry', (tester) async {
    when(() => cubit.state).thenReturn(
      const WatchlistState(
        status: WatchlistStatus.failure,
        failure: StorageFailure('db'),
      ),
    );
    await tester.pumpThemed(pane());
    expect(find.text('Saved data could not be read.'), findsOneWidget);
    await tester.tap(find.text('Try again'));
    verify(() => cubit.load()).called(1);
  });

  testWidgets('a failed edit shows a snack bar', (tester) async {
    whenListen(
      cubit,
      Stream.value(ready.copyWith(editFailure: const StorageFailure('db'))),
      initialState: ready,
    );
    await tester.pumpThemed(pane());
    await tester.pump();
    expect(find.text('The watchlist could not be saved'), findsOneWidget);
  });

  testWidgets('failed quotes show a notice', (tester) async {
    when(() => cubit.state)
        .thenReturn(ready.copyWith(quotesFailure: const ProviderFailure('x')));
    await tester.pumpThemed(pane());
    expect(find.text('Prices could not be updated'), findsOneWidget);
  });

  testWidgets('lays out on tablet, phone landscape and at 2x text, in RU', (
    tester,
  ) async {
    when(() => cubit.state).thenReturn(ready);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    for (final size in const [
      Size(1024, 1366),
      Size(844, 390),
      Size(390, 844),
    ]) {
      await tester.pumpThemed(pane(), size: size, locale: const Locale('ru'));
      expect(tester.takeException(), isNull);
    }
  });
}
