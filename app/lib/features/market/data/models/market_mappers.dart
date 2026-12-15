import 'package:sandchart_bridge/sandchart_bridge.dart';

import 'package:sandchart_mobile/features/chart/domain/entities/instrument.dart';
import 'package:sandchart_mobile/features/market/domain/entities/quote.dart';
import 'package:sandchart_mobile/features/market/domain/entities/watchlist_item.dart';

/// Bridge DTOs to domain entities and back. Ticks stay integers.
abstract final class MarketMappers {
  static Instrument instrument(InstrumentDto dto) => Instrument(
    id: InstrumentId(source: dto.source, symbol: dto.symbol),
    base: dto.base,
    quote: dto.quote,
    priceScale: dto.priceScale,
    qtyScale: dto.qtyScale,
  );

  static WatchlistItem watchlistItem(WatchlistItemDto dto) => WatchlistItem(
    id: InstrumentId(source: dto.source, symbol: dto.symbol),
    instrument: switch (dto.instrument) {
      final InstrumentDto i => instrument(i),
      null => null,
    },
  );

  static Quote quote(QuoteDto dto) => Quote(
    id: InstrumentId(source: dto.source, symbol: dto.symbol),
    last: dto.last,
    changeBp: dto.changeBp,
  );

  static InstrumentKeyDto key(InstrumentId id) =>
      InstrumentKeyDto(source: id.source, symbol: id.symbol);
}
