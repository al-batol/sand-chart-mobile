import 'package:injectable/injectable.dart';
import 'package:sandchart_bridge/sandchart_bridge.dart';

import 'package:sandchart_mobile/core/engine/engine_handle.dart';

/// The market calls of the Rust engine. May throw [BridgeError].
abstract interface class MarketDataSource {
  Future<int> syncInstruments(String source);
  Future<List<InstrumentDto>> search(String query, int limit);
  Future<List<WatchlistItemDto>> watchlist();
  Future<void> setWatchlist(List<InstrumentKeyDto> items);
  Future<List<QuoteDto>> watchlistQuotes();
}

@LazySingleton(as: MarketDataSource)
class MarketEngineDataSource implements MarketDataSource {
  const MarketEngineDataSource(this._handle);

  final EngineHandle _handle;

  @override
  Future<int> syncInstruments(String source) =>
      _handle.engine.syncInstruments(source: source);

  @override
  Future<List<InstrumentDto>> search(String query, int limit) =>
      _handle.engine.search(query: query, limit: limit);

  @override
  Future<List<WatchlistItemDto>> watchlist() => _handle.engine.watchlist();

  @override
  Future<void> setWatchlist(List<InstrumentKeyDto> items) =>
      _handle.engine.setWatchlist(items: items);

  @override
  Future<List<QuoteDto>> watchlistQuotes() => _handle.engine.watchlistQuotes();
}
