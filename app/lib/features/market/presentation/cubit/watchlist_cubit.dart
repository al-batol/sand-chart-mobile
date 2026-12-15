import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

import 'package:sandchart_mobile/core/error/failures.dart';
import 'package:sandchart_mobile/core/usecase/usecase.dart';
import 'package:sandchart_mobile/features/chart/domain/entities/instrument.dart';
import 'package:sandchart_mobile/features/chart/domain/usecases/last_chart_usecases.dart';
import 'package:sandchart_mobile/features/market/domain/entities/quote.dart';
import 'package:sandchart_mobile/features/market/domain/entities/watchlist_item.dart';
import 'package:sandchart_mobile/features/market/domain/usecases/edit_watchlist.dart';
import 'package:sandchart_mobile/features/market/domain/usecases/get_watchlist.dart';
import 'package:sandchart_mobile/features/market/domain/usecases/get_watchlist_quotes.dart';

part 'watchlist_cubit.freezed.dart';

enum WatchlistStatus { initial, loading, ready, failure }

@freezed
abstract class WatchlistState with _$WatchlistState {
  const factory WatchlistState({
    @Default(WatchlistStatus.initial) WatchlistStatus status,
    @Default(<WatchlistItem>[]) List<WatchlistItem> items,
    @Default(<InstrumentId, Quote>{}) Map<InstrumentId, Quote> quotes,

    /// Why loading the list failed (status failure).
    Failure? failure,

    /// Why the last add, remove or move failed; the list is unchanged.
    Failure? editFailure,

    /// Why the last quote refresh failed; older quotes stay shown.
    Failure? quotesFailure,
  }) = _WatchlistState;

  const WatchlistState._();

  bool contains(InstrumentId id) => items.any((i) => i.id == id);
}

/// App-wide (provided above the router): the watchlist tab, the search page's
/// stars and the tablet watchlist pane all show the same list.
@injectable
class WatchlistCubit extends Cubit<WatchlistState> {
  WatchlistCubit(
    this._get,
    this._quotes,
    this._add,
    this._remove,
    this._move,
    this._lastChart,
  ) : super(const WatchlistState());

  /// How often visible quotes refresh.
  static const Duration quoteInterval = Duration(seconds: 15);

  final GetWatchlist _get;
  final GetWatchlistQuotes _quotes;
  final AddToWatchlist _add;
  final RemoveFromWatchlist _remove;
  final MoveInWatchlist _move;
  final GetLastChart _lastChart;

  Timer? _poll;
  int _pollers = 0;

  Future<void> load() async {
    if (state.items.isEmpty) {
      emit(state.copyWith(status: WatchlistStatus.loading));
    }
    final result = await _get(const NoParams());
    emit(
      result.match(
        (failure) =>
            state.copyWith(status: WatchlistStatus.failure, failure: failure),
        (items) => state.copyWith(
          status: WatchlistStatus.ready,
          items: items,
          failure: null,
        ),
      ),
    );
    if (result.isRight()) await refreshQuotes();
  }

  Future<void> refreshQuotes() async {
    if (state.items.isEmpty) return;
    final result = await _quotes(const NoParams());
    if (isClosed) return;
    emit(
      result.match(
        (failure) => state.copyWith(quotesFailure: failure),
        (quotes) => state.copyWith(
          quotes: {for (final q in quotes) q.id: q},
          quotesFailure: null,
        ),
      ),
    );
  }

  Future<void> add(InstrumentId id) => _apply(_add(id), refresh: true);

  Future<void> remove(InstrumentId id) => _apply(_remove(id));

  Future<void> toggle(InstrumentId id) =>
      state.contains(id) ? remove(id) : add(id);

  /// [from] and [to] are indices in the current and in the new list.
  Future<void> move(int from, int to) async {
    if (from == to) return;
    // Show the new order at once; the engine's answer replaces it.
    final before = state.items;
    final items = [...before];
    if (from < 0 || from >= items.length || to < 0 || to >= items.length) {
      return;
    }
    items.insert(to, items.removeAt(from));
    emit(state.copyWith(items: items));
    await _apply(
      _move(MoveParams(from: from, to: to)),
      before: before,
    );
  }

  Future<void> _apply(
    Future<Either<Failure, List<WatchlistItem>>> edit, {
    List<WatchlistItem>? before,
    bool refresh = false,
  }) async {
    final previous = before ?? state.items;
    final result = await edit;
    if (isClosed) return;
    emit(
      result.match(
        (failure) => state.copyWith(items: previous, editFailure: failure),
        (items) => state.copyWith(
          status: WatchlistStatus.ready,
          items: items,
          editFailure: null,
        ),
      ),
    );
    if (refresh && result.isRight()) await refreshQuotes();
  }

  /// The timeframe code to open a watchlist pair's chart on: the one of the
  /// last opened chart, or [fallback] when there is none or it fails.
  Future<String> chartTimeframe({required String fallback}) async {
    final result = await _lastChart(const NoParams());
    return switch (result) {
      Right(value: final last) => last.timeframe.code,
      Left() => fallback,
    };
  }

  /// A screen that shows quotes calls this when it appears and
  /// [stopQuotePolling] when it goes; quotes refresh while any is visible.
  void startQuotePolling() {
    _pollers++;
    _poll ??= Timer.periodic(quoteInterval, (_) => refreshQuotes().ignore());
  }

  void stopQuotePolling() {
    if (_pollers > 0) _pollers--;
    if (_pollers == 0) {
      _poll?.cancel();
      _poll = null;
    }
  }

  @override
  Future<void> close() {
    _poll?.cancel();
    return super.close();
  }
}
