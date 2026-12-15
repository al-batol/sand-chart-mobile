//! The chart feature's bridge calls: live candles of the open chart, and the last opened
//! pair and timeframe. Loading a page of candles is `SandchartEngine::load_chart`.

use sandchart_core::{InstrumentId, Timeframe};
use sandchart_engine::LiveEvent;
use serde_json::Value;

use crate::api::dto::{BridgeError, CandleDto};
use crate::api::engine::SandchartEngine;
use crate::frb_generated::StreamSink;
use crate::runtime::runtime;

const LAST_INSTRUMENT: &str = "chart.lastInstrument";
const LAST_TIMEFRAME: &str = "chart.lastTimeframe";
const RESTORE_LAST: &str = "chart.restoreLast";

/// What a [`LiveEventDto`] reports.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum LiveEventKind {
    /// The newest candle changed: `candles` holds it. A `closed` one is final and stored.
    Candle,
    /// Candles missed while the stream was down, ascending. With `reset` the cached
    /// series was replaced and these candles replace the chart.
    Backfilled,
    /// The stream broke; the engine reconnects and backfills by itself.
    Disconnected,
}

/// One event of a live candle subscription. A flat struct rather than an enum with
/// data, so the generated Dart needs no `freezed`.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct LiveEventDto {
    pub kind: LiveEventKind,
    pub candles: Vec<CandleDto>,
    pub closed: bool,
    pub reset: bool,
}

impl From<LiveEvent> for LiveEventDto {
    fn from(e: LiveEvent) -> Self {
        match e {
            LiveEvent::Candle(live) => Self {
                kind: LiveEventKind::Candle,
                candles: vec![live.candle.into()],
                closed: live.closed,
                reset: false,
            },
            LiveEvent::Backfilled { candles, reset } => Self {
                kind: LiveEventKind::Backfilled,
                candles: candles.into_iter().map(Into::into).collect(),
                closed: true,
                reset,
            },
            LiveEvent::Disconnected => Self {
                kind: LiveEventKind::Disconnected,
                candles: Vec::new(),
                closed: false,
                reset: false,
            },
        }
    }
}

/// The chart to open at start-up, from the engine settings (shared with desktop).
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct LastChartDto {
    /// `source/symbol`, empty when no chart was opened yet.
    pub instrument: String,
    pub timeframe: String,
    /// The user's "open the last chart at start" setting.
    pub restore: bool,
}

pub(crate) fn parse_timeframe(code: &str) -> Result<Timeframe, BridgeError> {
    Timeframe::from_code(code)
        .ok_or_else(|| BridgeError::invalid(format!("unknown timeframe {code:?}")))
}

impl SandchartEngine {
    /// Live candles of one pair and timeframe, until Dart cancels the stream.
    ///
    /// Errors that stop the subscription before it starts (unknown pair, module off,
    /// too many streams) are returned; later trouble arrives as `Disconnected` and the
    /// engine recovers by itself.
    pub fn watch_live(
        &self,
        source: String,
        symbol: String,
        timeframe: String,
        sink: StreamSink<LiveEventDto>,
    ) -> Result<(), BridgeError> {
        let tf = parse_timeframe(&timeframe)?;
        let id = InstrumentId { source, symbol };
        let mut handle = {
            let _guard = runtime().enter();
            self.core().subscribe_live(&id, tf)?
        };
        runtime().spawn(async move {
            // Dropping `handle` at the end aborts the engine's stream task.
            while let Some(event) = handle.receiver().recv().await {
                if sink.add(LiveEventDto::from(event)).is_err() {
                    break; // the Dart stream was cancelled
                }
            }
        });
        Ok(())
    }

    /// The last opened chart and whether to restore it.
    pub fn last_chart(&self) -> Result<LastChartDto, BridgeError> {
        let settings = runtime().block_on(self.core().settings())?;
        let value = |key: &str| {
            settings
                .values
                .iter()
                .find(|(k, _)| *k == key)
                .map(|(_, v)| v)
        };
        let text = |key: &str| {
            value(key)
                .and_then(Value::as_str)
                .unwrap_or_default()
                .to_owned()
        };
        Ok(LastChartDto {
            instrument: text(LAST_INSTRUMENT),
            timeframe: text(LAST_TIMEFRAME),
            restore: value(RESTORE_LAST).and_then(Value::as_bool).unwrap_or(true),
        })
    }

    /// Remembers the open chart: `instrument` as `source/symbol`, `timeframe` as a code.
    pub fn set_last_chart(&self, instrument: String, timeframe: String) -> Result<(), BridgeError> {
        parse_timeframe(&timeframe)?;
        let engine = self.core();
        runtime().block_on(async {
            engine
                .set_setting(LAST_INSTRUMENT, Value::String(instrument))
                .await?;
            engine
                .set_setting(LAST_TIMEFRAME, Value::String(timeframe))
                .await
        })?;
        Ok(())
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::api::dto::BridgeErrorKind;
    use sandchart_core::Candle;
    use sandchart_data::LiveCandle;

    fn open_temp() -> (tempfile::TempDir, SandchartEngine) {
        let dir = tempfile::tempdir().unwrap();
        let engine = SandchartEngine::open(dir.path().display().to_string(), None).unwrap();
        (dir, engine)
    }

    const BAR: Candle = Candle {
        open_time: 1_700_000_000_000,
        open: 100,
        high: 110,
        low: 90,
        close: 105,
        volume: 7,
    };

    #[test]
    fn live_events_convert_exactly() {
        let e = LiveEventDto::from(LiveEvent::Candle(LiveCandle {
            candle: BAR,
            closed: true,
        }));
        assert_eq!(e.kind, LiveEventKind::Candle);
        assert!(e.closed);
        assert_eq!(
            e.candles,
            vec![CandleDto {
                open_time: 1_700_000_000_000,
                open: 100,
                high: 110,
                low: 90,
                close: 105,
                volume: 7,
            }]
        );
        let b = LiveEventDto::from(LiveEvent::Backfilled {
            candles: vec![BAR, BAR],
            reset: true,
        });
        assert_eq!(
            (b.kind, b.candles.len(), b.reset),
            (LiveEventKind::Backfilled, 2, true)
        );
        let d = LiveEventDto::from(LiveEvent::Disconnected);
        assert_eq!(d.kind, LiveEventKind::Disconnected);
        assert!(d.candles.is_empty());
    }

    #[test]
    fn a_fresh_database_has_no_last_chart() {
        let (_dir, engine) = open_temp();
        let last = engine.last_chart().unwrap();
        assert_eq!(last.instrument, "");
        assert_eq!(last.timeframe, "1h");
        assert!(last.restore);
    }

    #[test]
    fn last_chart_round_trips() {
        let (_dir, engine) = open_temp();
        engine
            .set_last_chart("binance/ETHUSDT".into(), "4h".into())
            .unwrap();
        let last = engine.last_chart().unwrap();
        assert_eq!(last.instrument, "binance/ETHUSDT");
        assert_eq!(last.timeframe, "4h");
    }

    #[test]
    fn a_bad_timeframe_is_refused() {
        let (_dir, engine) = open_temp();
        let err = engine
            .set_last_chart("binance/ETHUSDT".into(), "7x".into())
            .unwrap_err();
        assert_eq!(err.kind, BridgeErrorKind::InvalidInput);
    }

    #[test]
    fn live_of_an_unknown_pair_is_refused_before_streaming() {
        let (_dir, engine) = open_temp();
        // A sink cannot be built outside Dart, so check the same path watch_live takes.
        let _guard = runtime().enter();
        let err = engine
            .core()
            .subscribe_live(
                &InstrumentId {
                    source: "binance".into(),
                    symbol: "NOPEUSDT".into(),
                },
                Timeframe::H1,
            )
            .map(|_| ())
            .map_err(BridgeError::from)
            .unwrap_err();
        assert_eq!(err.kind, BridgeErrorKind::InvalidInput);
    }
}
