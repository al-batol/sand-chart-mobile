import 'dart:async';

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

import 'package:sandchart_mobile/core/error/failures.dart';
import 'package:sandchart_mobile/features/chart/domain/entities/instrument.dart';
import 'package:sandchart_mobile/features/market/domain/usecases/search_instruments.dart';
import 'package:sandchart_mobile/features/market/domain/usecases/sync_instruments.dart';

part 'search_bloc.freezed.dart';

sealed class SearchEvent {
  const SearchEvent();
}

/// The search page opened: refresh the pair list, then search again.
final class SearchStarted extends SearchEvent {
  const SearchStarted();
}

/// The user typed. Debounced; a newer query cancels an older search.
final class SearchQueryChanged extends SearchEvent {
  const SearchQueryChanged(this.query);
  final String query;
}

/// Repeat the last search (after a failure).
final class SearchRetried extends SearchEvent {
  const SearchRetried();
}

enum SearchStatus { initial, loading, ready, failure }

@freezed
abstract class SearchState with _$SearchState {
  const factory SearchState({
    @Default(SearchStatus.initial) SearchStatus status,
    @Default('') String query,
    @Default(<Instrument>[]) List<Instrument> results,

    /// The pair list is being refreshed from the exchange.
    @Default(false) bool syncing,

    /// Why the last search failed (status failure).
    Failure? failure,

    /// Why the pair list could not be refreshed; search still uses the saved
    /// list.
    Failure? syncFailure,
  }) = _SearchState;
}

/// Pair search: debounced, restartable, with a pair-list sync on start.
@injectable
class SearchBloc extends Bloc<SearchEvent, SearchState> {
  SearchBloc(SearchInstruments search, SyncInstruments sync)
    : this.withDebounce(search, sync, defaultDebounce);

  /// For tests: a custom (often zero) debounce.
  SearchBloc.withDebounce(this._search, this._sync, Duration debounce)
    : super(const SearchState()) {
    on<SearchStarted>(_onStarted, transformer: droppable());
    on<SearchQueryChanged>(
      _onQueryChanged,
      transformer: debounceRestartable(debounce),
    );
    on<SearchRetried>(_onRetried, transformer: restartable());
  }

  static const Duration defaultDebounce = Duration(milliseconds: 250);

  /// The data source whose pairs the search page syncs.
  static const String source = InstrumentId.defaultSource;

  final SearchInstruments _search;
  final SyncInstruments _sync;

  Future<void> _onStarted(
    SearchStarted event,
    Emitter<SearchState> emit,
  ) async {
    emit(state.copyWith(syncing: true, syncFailure: null));
    final result = await _sync(source);
    emit(
      state.copyWith(
        syncing: false,
        syncFailure: result.getLeft().toNullable(),
      ),
    );
    if (result.isRight() && state.query.trim().isNotEmpty) {
      await _run(state.query, emit);
    }
  }

  Future<void> _onQueryChanged(
    SearchQueryChanged event,
    Emitter<SearchState> emit,
  ) => _run(event.query, emit);

  Future<void> _onRetried(SearchRetried event, Emitter<SearchState> emit) =>
      _run(state.query, emit);

  Future<void> _run(String query, Emitter<SearchState> emit) async {
    if (query.trim().isEmpty) {
      emit(
        state.copyWith(
          status: SearchStatus.initial,
          query: query,
          results: const [],
          failure: null,
        ),
      );
      return;
    }
    emit(state.copyWith(status: SearchStatus.loading, query: query));
    final result = await _search(SearchParams(query));
    emit(
      result.match(
        (failure) =>
            state.copyWith(status: SearchStatus.failure, failure: failure),
        (results) => state.copyWith(
          status: SearchStatus.ready,
          results: results,
          failure: null,
        ),
      ),
    );
  }
}

/// Waits until events stop for [duration], then handles the last one; a new
/// event cancels the handler still running (bloc_concurrency `restartable`).
EventTransformer<E> debounceRestartable<E>(Duration duration) =>
    (events, mapper) => restartable<E>()(_debounce(events, duration), mapper);

Stream<E> _debounce<E>(Stream<E> source, Duration duration) {
  Timer? timer;
  StreamSubscription<E>? sub;
  late final StreamController<E> out;
  out = StreamController<E>(
    onListen: () {
      sub = source.listen(
        (e) {
          timer?.cancel();
          timer = Timer(duration, () => out.add(e));
        },
        onError: out.addError,
        onDone: () {
          timer?.cancel();
          unawaited(out.close());
        },
      );
    },
    onCancel: () {
      timer?.cancel();
      return sub?.cancel();
    },
  );
  return out.stream;
}
