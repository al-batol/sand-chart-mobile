//! Market work package: the watchlist and its 24 h quotes. Pair search and
//! instrument sync are on [`SandchartEngine`] in `engine.rs`.

use sandchart_core::InstrumentId;

use crate::api::dto::{BridgeError, InstrumentDto};
use crate::api::engine::SandchartEngine;
use crate::runtime::runtime;

/// How many search rows to scan when resolving a watchlist pair to its instrument.
const RESOLVE_LIMIT: usize = 50;

/// A pair by its key: data source (`binance`) and symbol (`BTCUSDT`).
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct InstrumentKeyDto {
    pub source: String,
    pub symbol: String,
}

impl From<InstrumentKeyDto> for InstrumentId {
    fn from(k: InstrumentKeyDto) -> Self {
        Self {
            source: k.source,
            symbol: k.symbol,
        }
    }
}

/// One watchlist row. `instrument` is `None` when the pair is not in the local
/// instrument list (not synced yet, or delisted): the row still shows its symbol.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct WatchlistItemDto {
    pub source: String,
    pub symbol: String,
    pub instrument: Option<InstrumentDto>,
}

/// The 24 h change of one watchlist pair: last price in price ticks and the
/// change in basis points (1.84 % is `184`).
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct QuoteDto {
    pub source: String,
    pub symbol: String,
    pub last: i64,
    pub change_bp: i32,
}

impl SandchartEngine {
    /// The watchlist in its saved order.
    pub fn watchlist(&self) -> Result<Vec<WatchlistItemDto>, BridgeError> {
        let engine = self.core();
        engine
            .watchlist()?
            .into_iter()
            .map(|id| {
                let instrument = engine
                    .search_all(&id.symbol, RESOLVE_LIMIT)?
                    .into_iter()
                    .find(|i| i.id == id)
                    .map(InstrumentDto::from);
                Ok(WatchlistItemDto {
                    source: id.source,
                    symbol: id.symbol,
                    instrument,
                })
            })
            .collect()
    }

    /// Replaces the whole watchlist with `items`, in that order. A pair listed twice
    /// keeps its first place.
    pub fn set_watchlist(&self, items: Vec<InstrumentKeyDto>) -> Result<(), BridgeError> {
        let mut ids: Vec<InstrumentId> = Vec::with_capacity(items.len());
        for id in items.into_iter().map(InstrumentId::from) {
            if id.source.is_empty() || id.symbol.is_empty() {
                return Err(BridgeError::invalid("empty source or symbol"));
            }
            if !ids.contains(&id) {
                ids.push(id);
            }
        }
        Ok(self.core().set_watchlist(&ids)?)
    }

    /// 24 h quotes for the watchlist: one provider call per source. Pairs without a
    /// provider (CSV imports, a module that is off, unknown pairs) are left out.
    pub fn watchlist_quotes(&self) -> Result<Vec<QuoteDto>, BridgeError> {
        let changes = runtime().block_on(self.core().watchlist_quotes())?;
        Ok(changes
            .into_iter()
            .map(|c| QuoteDto {
                source: c.id.source,
                symbol: c.id.symbol,
                last: c.last,
                change_bp: c.change_bp,
            })
            .collect())
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::api::dto::BridgeErrorKind;

    fn open_temp() -> (tempfile::TempDir, SandchartEngine) {
        let dir = tempfile::tempdir().unwrap();
        let engine = SandchartEngine::open(dir.path().display().to_string(), None).unwrap();
        (dir, engine)
    }

    fn key(source: &str, symbol: &str) -> InstrumentKeyDto {
        InstrumentKeyDto {
            source: source.into(),
            symbol: symbol.into(),
        }
    }

    #[test]
    fn a_new_database_has_an_empty_watchlist() {
        let (_dir, engine) = open_temp();
        assert!(engine.watchlist().unwrap().is_empty());
    }

    #[test]
    fn watchlist_keeps_the_saved_order() {
        let (_dir, engine) = open_temp();
        engine
            .set_watchlist(vec![key("binance", "ETHUSDT"), key("binance", "BTCUSDT")])
            .unwrap();
        let list = engine.watchlist().unwrap();
        let symbols: Vec<&str> = list.iter().map(|i| i.symbol.as_str()).collect();
        assert_eq!(symbols, ["ETHUSDT", "BTCUSDT"]);
        assert!(list.iter().all(|i| i.source == "binance"));
    }

    #[test]
    fn an_unsynced_pair_has_no_instrument() {
        let (_dir, engine) = open_temp();
        engine
            .set_watchlist(vec![key("binance", "BTCUSDT")])
            .unwrap();
        assert_eq!(engine.watchlist().unwrap()[0].instrument, None);
    }

    #[test]
    fn a_pair_listed_twice_keeps_its_first_place() {
        let (_dir, engine) = open_temp();
        engine
            .set_watchlist(vec![
                key("binance", "BTCUSDT"),
                key("binance", "ETHUSDT"),
                key("binance", "BTCUSDT"),
            ])
            .unwrap();
        let symbols: Vec<String> = engine
            .watchlist()
            .unwrap()
            .into_iter()
            .map(|i| i.symbol)
            .collect();
        assert_eq!(symbols, ["BTCUSDT", "ETHUSDT"]);
    }

    #[test]
    fn setting_an_empty_list_clears_the_watchlist() {
        let (_dir, engine) = open_temp();
        engine
            .set_watchlist(vec![key("binance", "BTCUSDT")])
            .unwrap();
        engine.set_watchlist(vec![]).unwrap();
        assert!(engine.watchlist().unwrap().is_empty());
    }

    #[test]
    fn an_empty_symbol_is_refused() {
        let (_dir, engine) = open_temp();
        let err = engine.set_watchlist(vec![key("binance", "")]).unwrap_err();
        assert_eq!(err.kind, BridgeErrorKind::InvalidInput);
    }

    #[test]
    fn quotes_skip_pairs_the_engine_does_not_know() {
        // No instrument is synced, so the engine has nothing to ask the provider for
        // and must not touch the network.
        let (_dir, engine) = open_temp();
        engine
            .set_watchlist(vec![key("binance", "BTCUSDT"), key("csv", "MYDATA")])
            .unwrap();
        assert!(engine.watchlist_quotes().unwrap().is_empty());
    }
}
