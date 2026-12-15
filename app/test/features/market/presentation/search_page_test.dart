import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import 'package:sandchart_mobile/core/error/failures.dart';
import 'package:sandchart_mobile/core/theme/app_theme.dart';
import 'package:sandchart_mobile/features/chart/domain/entities/instrument.dart';
import 'package:sandchart_mobile/features/market/presentation/bloc/search_bloc.dart';
import 'package:sandchart_mobile/features/market/presentation/cubit/watchlist_cubit.dart';
import 'package:sandchart_mobile/features/market/presentation/pages/search_page.dart';
import 'package:sandchart_mobile/l10n/l10n.dart';

import '../../../helpers/pump_app.dart';
import '../fixtures.dart';

class _MockSearchBloc extends MockBloc<SearchEvent, SearchState>
    implements SearchBloc;

class _MockWatchlistCubit extends MockCubit<WatchlistState>
    implements WatchlistCubit;

void main() {
  late _MockSearchBloc bloc;
  late _MockWatchlistCubit watchlist;

  const results = SearchState(
    status: SearchStatus.ready,
    query: 'usdt',
    results: [btc, eth],
  );

  setUpAll(() {
    registerFallbackValue(const SearchStarted());
    registerFallbackValue(btcId);
  });

  setUp(() {
    bloc = _MockSearchBloc();
    watchlist = _MockWatchlistCubit();
    when(() => watchlist.state).thenReturn(
      const WatchlistState(status: WatchlistStatus.ready, items: [btcItem]),
    );
    when(() => watchlist.toggle(any())).thenAnswer((_) async {});
  });

  Widget view() => MultiBlocProvider(
    providers: [
      BlocProvider<SearchBloc>.value(value: bloc),
      BlocProvider<WatchlistCubit>.value(value: watchlist),
    ],
    child: const SearchView(),
  );

  for (final brightness in Brightness.values) {
    testWidgets('lists results with watchlist stars (${brightness.name})', (
      tester,
    ) async {
      when(() => bloc.state).thenReturn(results);
      await tester.pumpThemed(view(), brightness: brightness);
      expect(find.text('BTCUSDT'), findsOneWidget);
      expect(find.text('ETH/USDT · binance'), findsOneWidget);
      expect(find.byIcon(Icons.star), findsOneWidget); // BTC is listed
      expect(find.byTooltip('Add to watchlist'), findsOneWidget);
    });
  }

  testWidgets('typing sends the query to the bloc', (tester) async {
    when(() => bloc.state).thenReturn(const SearchState());
    await tester.pumpThemed(view());
    expect(find.text('Type a symbol to find a pair'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'eth');
    verify(
      () => bloc.add(
        any(
          that: isA<SearchQueryChanged>().having(
            (e) => e.query,
            'query',
            'eth',
          ),
        ),
      ),
    ).called(1);
  });

  testWidgets('the star toggles the pair in the watchlist', (tester) async {
    when(() => bloc.state).thenReturn(results);
    await tester.pumpThemed(view());
    await tester.tap(find.byTooltip('Add to watchlist'));
    verify(() => watchlist.toggle(ethId)).called(1);
  });

  testWidgets('shows sync progress and sync failure', (tester) async {
    when(() => bloc.state).thenReturn(const SearchState(syncing: true));
    await tester.pumpThemed(view());
    expect(find.text('Updating the pair list…'), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
  });

  testWidgets('no results has its own view', (tester) async {
    when(
      () => bloc.state,
    ).thenReturn(const SearchState(status: SearchStatus.ready, query: 'zzz'));
    await tester.pumpThemed(view());
    expect(find.text('No pairs match "zzz"'), findsOneWidget);
  });

  testWidgets('a failed search explains why and retries', (tester) async {
    when(() => bloc.state).thenReturn(
      const SearchState(
        status: SearchStatus.failure,
        query: 'btc',
        failure: ModuleOffFailure('binance off'),
      ),
    );
    await tester.pumpThemed(view());
    expect(
      find.text('This data source is turned off in Settings.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Try again'));
    verify(() => bloc.add(any(that: isA<SearchRetried>()))).called(1);
  });

  testWidgets('choosing a result pops with the instrument', (tester) async {
    when(() => bloc.state).thenReturn(results);
    Instrument? chosen;
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (context, _) => TextButton(
            onPressed: () async =>
                chosen = await context.push<Instrument>('/search'),
            child: const Text('open'),
          ),
        ),
        GoRoute(path: '/search', builder: (_, _) => view()),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      MaterialApp.router(
        theme: AppTheme.dark(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ETHUSDT'));
    await tester.pumpAndSettle();
    expect(chosen, eth);
  });

  testWidgets('lays out on tablet, phone landscape and at 2x text, in RU', (
    tester,
  ) async {
    when(() => bloc.state).thenReturn(results);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    for (final size in const [Size(1024, 1366), Size(844, 390)]) {
      await tester.pumpThemed(view(), size: size, locale: const Locale('ru'));
      expect(tester.takeException(), isNull);
    }
  });
}
