import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import 'package:sandchart_mobile/core/error/failures.dart';
import 'package:sandchart_mobile/core/usecase/usecase.dart';
import 'package:sandchart_mobile/features/chart/domain/entities/instrument.dart';
import 'package:sandchart_mobile/features/market/domain/entities/watchlist_item.dart';
import 'package:sandchart_mobile/features/market/domain/repositories/market_repository.dart';
import 'package:sandchart_mobile/features/market/domain/usecases/edit_watchlist.dart';
import 'package:sandchart_mobile/features/market/domain/usecases/get_watchlist.dart';
import 'package:sandchart_mobile/features/market/domain/usecases/get_watchlist_quotes.dart';
import 'package:sandchart_mobile/features/market/domain/usecases/search_instruments.dart';
import 'package:sandchart_mobile/features/market/domain/usecases/sync_instruments.dart';

import '../fixtures.dart';

class _MockRepo extends Mock implements MarketRepository;

/// A repository whose saved list behaves like the engine's.
void _backWithList(_MockRepo repo, List<WatchlistItem> initial) {
  var saved = initial;
  final known = {
    for (final i in [btcItem, ethItem, solItem]) i.id: i,
  };
  when(repo.watchlist).thenAnswer((_) async => Right(saved));
  when(() => repo.saveWatchlist(any())).thenAnswer((inv) async {
    final ids = inv.positionalArguments.first as List<InstrumentId>;
    saved = [for (final id in ids) known[id] ?? WatchlistItem(id: id)];
    return const Right(unit);
  });
}

void main() {
  late _MockRepo repo;

  setUpAll(() => registerFallbackValue(<InstrumentId>[]));
  setUp(() => repo = _MockRepo());

  group('SearchInstruments', () {
    test('passes the trimmed query and limit to the repository', () async {
      when(() => repo.search('btc', 50))
          .thenAnswer((_) async => const Right([btc]));
      final result = await SearchInstruments(repo)(const SearchParams(' btc '));
      expect(result.getRight().toNullable(), [btc]);
    });

    test('a blank query matches nothing without asking the engine', () async {
      final result = await SearchInstruments(repo)(const SearchParams('  '));
      expect(result.getRight().toNullable(), isEmpty);
      verifyNever(() => repo.search(any(), any()));
    });
  });

  test('SyncInstruments syncs the given source', () async {
    when(() => repo.syncInstruments('binance'))
        .thenAnswer((_) async => const Right(3000));
    expect(
      (await SyncInstruments(repo)('binance')).getRight().toNullable(),
      3000,
    );
  });

  test('GetWatchlist and GetWatchlistQuotes forward the repository', () async {
    when(repo.watchlist).thenAnswer((_) async => const Right([btcItem]));
    when(repo.watchlistQuotes).thenAnswer((_) async => const Right([btcQuote]));
    expect(
      (await GetWatchlist(repo)(const NoParams())).getRight().toNullable(),
      [btcItem],
    );
    expect(
      (await GetWatchlistQuotes(repo)(const NoParams()))
          .getRight()
          .toNullable(),
      [btcQuote],
    );
  });

  group('AddToWatchlist', () {
    test('appends a new pair and returns the saved list', () async {
      _backWithList(repo, [btcItem]);
      final result = await AddToWatchlist(repo)(ethId);
      expect(result.getRight().toNullable(), [btcItem, ethItem]);
    });

    test('a pair already listed stays in place and nothing is saved', () async {
      _backWithList(repo, [btcItem, ethItem]);
      final result = await AddToWatchlist(repo)(btcId);
      expect(result.getRight().toNullable(), [btcItem, ethItem]);
      verifyNever(() => repo.saveWatchlist(any()));
    });

    test('a failed save is returned as is', () async {
      when(repo.watchlist).thenAnswer((_) async => const Right([]));
      when(() => repo.saveWatchlist(any()))
          .thenAnswer((_) async => const Left(StorageFailure('disk')));
      final result = await AddToWatchlist(repo)(btcId);
      expect(result.getLeft().toNullable(), const StorageFailure('disk'));
    });

    test('a failed read saves nothing', () async {
      when(repo.watchlist)
          .thenAnswer((_) async => const Left(StorageFailure('disk')));
      final result = await AddToWatchlist(repo)(btcId);
      expect(result.isLeft(), isTrue);
      verifyNever(() => repo.saveWatchlist(any()));
    });
  });

  group('RemoveFromWatchlist', () {
    test('removes the pair', () async {
      _backWithList(repo, [btcItem, ethItem, solItem]);
      final result = await RemoveFromWatchlist(repo)(ethId);
      expect(result.getRight().toNullable(), [btcItem, solItem]);
    });

    test('an absent pair changes nothing', () async {
      _backWithList(repo, [btcItem]);
      await RemoveFromWatchlist(repo)(ethId);
      verifyNever(() => repo.saveWatchlist(any()));
    });
  });

  group('MoveInWatchlist', () {
    test('moves down: [btc, eth, sol] 0 -> 2 gives [eth, sol, btc]', () async {
      _backWithList(repo, [btcItem, ethItem, solItem]);
      final result = await MoveInWatchlist(repo)(
        const MoveParams(from: 0, to: 2),
      );
      expect(result.getRight().toNullable(), [ethItem, solItem, btcItem]);
    });

    test('moves up: [btc, eth, sol] 2 -> 0 gives [sol, btc, eth]', () async {
      _backWithList(repo, [btcItem, ethItem, solItem]);
      final result = await MoveInWatchlist(repo)(
        const MoveParams(from: 2, to: 0),
      );
      expect(result.getRight().toNullable(), [solItem, btcItem, ethItem]);
    });

    test('out of range or same index saves nothing', () async {
      _backWithList(repo, [btcItem, ethItem]);
      await MoveInWatchlist(repo)(const MoveParams(from: 1, to: 1));
      await MoveInWatchlist(repo)(const MoveParams(from: 0, to: 5));
      verifyNever(() => repo.saveWatchlist(any()));
    });
  });
}
