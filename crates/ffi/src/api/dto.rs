//! Plain data that crosses the bridge. Prices and volumes stay integer ticks (`i64`);
//! the Dart side scales them with `price_scale` / `qty_scale`, never with floats.

use sandchart_core::{Candle, Instrument};
use sandchart_engine::{ConnectionState, EngineError};

/// Must match the `rev` of the core crates in the workspace `Cargo.toml`.
pub(crate) const CORE_REVISION: &str = "8ca6aa51a7bc17ad310d71c92dbdc478b1860117";

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct InstrumentDto {
    pub source: String,
    pub symbol: String,
    pub base: String,
    pub quote: String,
    pub price_scale: u8,
    pub qty_scale: u8,
}

impl From<Instrument> for InstrumentDto {
    fn from(i: Instrument) -> Self {
        Self {
            source: i.id.source,
            symbol: i.id.symbol,
            base: i.base,
            quote: i.quote,
            price_scale: i.price_scale,
            qty_scale: i.qty_scale,
        }
    }
}

/// One OHLCV bar: `open_time` in ms since the Unix epoch (UTC), prices in price ticks,
/// volume in quantity ticks.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub struct CandleDto {
    pub open_time: i64,
    pub open: i64,
    pub high: i64,
    pub low: i64,
    pub close: i64,
    pub volume: i64,
}

impl From<Candle> for CandleDto {
    fn from(c: Candle) -> Self {
        Self {
            open_time: c.open_time,
            open: c.open,
            high: c.high,
            low: c.low,
            close: c.close,
            volume: c.volume,
        }
    }
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct ChartPageDto {
    pub instrument: InstrumentDto,
    pub candles: Vec<CandleDto>,
    pub at_history_start: bool,
    /// Set when the provider failed and the cache was served instead.
    pub warning: Option<String>,
    /// The id of the pair's module when it is off.
    pub module_off: Option<String>,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum ConnectionDto {
    Connecting,
    Connected,
    Reconnecting,
    Offline,
}

impl From<ConnectionState> for ConnectionDto {
    fn from(s: ConnectionState) -> Self {
        match s {
            ConnectionState::Connecting => Self::Connecting,
            ConnectionState::Connected => Self::Connected,
            ConnectionState::Reconnecting => Self::Reconnecting,
            ConnectionState::Offline => Self::Offline,
        }
    }
}

/// An engine error as the Dart data layer sees it: a stable `kind` to map to a
/// `Failure`, and the engine's English message for logs.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct BridgeError {
    pub kind: BridgeErrorKind,
    pub message: String,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum BridgeErrorKind {
    /// The data provider (exchange) failed or refused.
    Provider,
    /// The local database failed.
    Storage,
    /// The caller sent something the engine refuses (unknown pair, bad timeframe, ...).
    InvalidInput,
    /// The module serving this source is off.
    ModuleOff,
    Other,
}

impl std::fmt::Display for BridgeError {
    fn fmt(&self, f: &mut std::fmt::Formatter<'_>) -> std::fmt::Result {
        f.write_str(&self.message)
    }
}

impl std::error::Error for BridgeError {}

impl BridgeError {
    pub(crate) fn invalid(message: impl Into<String>) -> Self {
        Self {
            kind: BridgeErrorKind::InvalidInput,
            message: message.into(),
        }
    }
}

impl From<EngineError> for BridgeError {
    fn from(e: EngineError) -> Self {
        let kind = match &e {
            EngineError::Provider(_) => BridgeErrorKind::Provider,
            EngineError::Store(_) | EngineError::Io(_) => BridgeErrorKind::Storage,
            EngineError::UnknownSource(_)
            | EngineError::UnknownInstrument(_)
            | EngineError::Decimal(_)
            | EngineError::Setting(_)
            | EngineError::Module(_)
            // A refused module file, an unknown indicator id or a bad parameter.
            | EngineError::Indicator(_) => BridgeErrorKind::InvalidInput,
            EngineError::ModuleOff { .. } => BridgeErrorKind::ModuleOff,
            _ => BridgeErrorKind::Other,
        };
        Self {
            kind,
            message: e.to_string(),
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn candle_keeps_exact_ticks() {
        let c = Candle {
            open_time: 1_700_000_000_000,
            open: 4_250_012,
            high: i64::MAX,
            low: 1,
            close: 4_250_013,
            volume: 987_654_321,
        };
        let dto = CandleDto::from(c);
        assert_eq!(dto.high, i64::MAX);
        assert_eq!(dto.open, 4_250_012);
        assert_eq!(dto.volume, 987_654_321);
    }

    #[test]
    fn unknown_source_is_invalid_input() {
        let e = BridgeError::from(EngineError::UnknownSource("nope".into()));
        assert_eq!(e.kind, BridgeErrorKind::InvalidInput);
        assert!(e.message.contains("nope"));
    }

    #[test]
    fn refused_indicator_is_invalid_input() {
        let e = BridgeError::from(EngineError::Indicator("not a component".into()));
        assert_eq!(e.kind, BridgeErrorKind::InvalidInput);
        assert!(e.message.contains("not a component"));
    }
}
