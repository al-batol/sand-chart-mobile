import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import 'package:sandchart_mobile/core/error/failures.dart';
import 'package:sandchart_mobile/features/market/domain/usecases/search_instruments.dart';
import 'package:sandchart_mobile/features/market/domain/usecases/sync_instruments.dart';
import 'package:sandchart_mobile/features/market/presentation/bloc/search_bloc.dart';

import '../fixtures.dart';

class _MockSearch extends Mock implements SearchInstruments;

class _MockSync extends Mock implements SyncInstruments;

void main() {
  const debounce = Duration(milliseconds: 20);
  const wait = Duration(milliseconds: 60);
  late _MockSearch search;
  late _MockSync sync;

  setUpAll(() => registerFallbackValue(const SearchParams('')));
  setUp(() {
    search = _MockSearch();
    sync = _MockSync();
    when(() => search(any())).thenAnswer((_) async => const Right([btc]));
    when(() => sync(any())).thenAnswer((_) async => const Right(3000));
  });

  SearchBloc build() => SearchBloc.withDebounce(search, sync, debounce);

  blocTest<SearchBloc, SearchState>(
    'start syncs the pair list',
    build: build,
    act: (bloc) => bloc.add(const SearchStarted()),
    expect: () => const [SearchState(syncing: true), SearchState()],
    verify: (_) => verify(() => sync('binance')).called(1),
  );

  blocTest<SearchBloc, SearchState>(
    'a failed sync is reported but search keeps working',
    setUp: () =>
        when(() => sync(any()))
            .thenAnswer((_) async => const Left(ProviderFailure('451'))),
    build: build,
    act: (bloc) => bloc.add(const SearchStarted()),
    expect: () => const [
      SearchState(syncing: true),
      SearchState(syncFailure: ProviderFailure('451')),
    ],
  );

  blocTest<SearchBloc, SearchState>(
    'typing fast searches once, for the last query',
    build: build,
    act: (bloc) => bloc
      ..add(const SearchQueryChanged('b'))
      ..add(const SearchQueryChanged('bt'))
      ..add(const SearchQueryChanged('btc')),
    wait: wait,
    expect: () => const [
      SearchState(status: SearchStatus.loading, query: 'btc'),
      SearchState(status: SearchStatus.ready, query: 'btc', results: [btc]),
    ],
    verify: (_) {
      verify(() => search(const SearchParams('btc'))).called(1);
      verifyNoMoreInteractions(search);
    },
  );

  blocTest<SearchBloc, SearchState>(
    'clearing the query clears the results without searching',
    build: build,
    seed: () => const SearchState(
      status: SearchStatus.ready,
      query: 'btc',
      results: [btc],
    ),
    act: (bloc) => bloc.add(const SearchQueryChanged('')),
    wait: wait,
    expect: () => const [SearchState()],
    verify: (_) => verifyNever(() => search(any())),
  );

  blocTest<SearchBloc, SearchState>(
    'a failed search shows the failure, retry searches again',
    setUp: () {
      var calls = 0;
      when(() => search(any())).thenAnswer(
        (_) async => calls++ == 0
            ? const Left(StorageFailure('db'))
            : const Right([btc]),
      );
    },
    build: build,
    act: (bloc) async {
      bloc.add(const SearchQueryChanged('btc'));
      await Future<void>.delayed(wait);
      bloc.add(const SearchRetried());
    },
    wait: wait,
    expect: () => const [
      SearchState(status: SearchStatus.loading, query: 'btc'),
      SearchState(
        status: SearchStatus.failure,
        query: 'btc',
        failure: StorageFailure('db'),
      ),
      SearchState(
        status: SearchStatus.loading,
        query: 'btc',
        failure: StorageFailure('db'),
      ),
      SearchState(status: SearchStatus.ready, query: 'btc', results: [btc]),
    ],
  );

  blocTest<SearchBloc, SearchState>(
    'after a sync the current query is searched again',
    build: build,
    seed: () => const SearchState(status: SearchStatus.ready, query: 'eth'),
    act: (bloc) => bloc.add(const SearchStarted()),
    expect: () => const [
      SearchState(status: SearchStatus.ready, query: 'eth', syncing: true),
      SearchState(status: SearchStatus.ready, query: 'eth'),
      SearchState(status: SearchStatus.loading, query: 'eth'),
      SearchState(status: SearchStatus.ready, query: 'eth', results: [btc]),
    ],
  );
}
