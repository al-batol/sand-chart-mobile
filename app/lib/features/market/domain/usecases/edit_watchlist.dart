import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import 'package:sandchart_mobile/core/error/failures.dart';
import 'package:sandchart_mobile/core/usecase/usecase.dart';
import 'package:sandchart_mobile/features/chart/domain/entities/instrument.dart';
import 'package:sandchart_mobile/features/market/domain/entities/watchlist_item.dart';
import 'package:sandchart_mobile/features/market/domain/repositories/market_repository.dart';

/// Reads the saved list, applies [edit] to its ids, saves the result and reads
/// it back, so callers always show what the engine stored. When [edit]
/// returns `null` nothing is saved.
Future<Either<Failure, List<WatchlistItem>>> _edit(
  MarketRepository repository,
  List<InstrumentId>? Function(List<InstrumentId> ids) edit,
) async {
  final current = await repository.watchlist();
  if (current case Left(:final value)) return Left(value);
  final items = current.getOrElse((_) => const []);
  final next = edit([for (final i in items) i.id]);
  if (next == null) return Right(items);
  final saved = await repository.saveWatchlist(next);
  if (saved case Left(:final value)) return Left(value);
  return await repository.watchlist();
}

/// Appends a pair to the watchlist; a pair already there stays where it is.
@injectable
class AddToWatchlist implements UseCase<List<WatchlistItem>, InstrumentId> {
  const AddToWatchlist(this._repository);

  final MarketRepository _repository;

  @override
  Future<Either<Failure, List<WatchlistItem>>> call(InstrumentId id) =>
      _edit(_repository, (ids) => ids.contains(id) ? null : [...ids, id]);
}

/// Removes a pair from the watchlist; an absent pair changes nothing.
@injectable
class RemoveFromWatchlist
    implements UseCase<List<WatchlistItem>, InstrumentId> {
  const RemoveFromWatchlist(this._repository);

  final MarketRepository _repository;

  @override
  Future<Either<Failure, List<WatchlistItem>>> call(InstrumentId id) => _edit(
    _repository,
    (ids) => ids.contains(id) ? [...ids.where((i) => i != id)] : null,
  );
}

/// Moves the pair at [from] so it ends up at index [to] of the new list.
final class MoveParams extends Equatable {
  const MoveParams({required this.from, required this.to});

  final int from;
  final int to;

  @override
  List<Object?> get props => [from, to];
}

@injectable
class MoveInWatchlist implements UseCase<List<WatchlistItem>, MoveParams> {
  const MoveInWatchlist(this._repository);

  final MarketRepository _repository;

  @override
  Future<Either<Failure, List<WatchlistItem>>> call(MoveParams params) =>
      _edit(_repository, (ids) {
        final MoveParams(:from, :to) = params;
        if (from == to) return null;
        if (from < 0 || from >= ids.length || to < 0 || to >= ids.length) {
          return null;
        }
        final next = [...ids];
        final moved = next.removeAt(from);
        return next..insert(to, moved);
      });
}
