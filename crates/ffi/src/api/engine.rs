//! The engine handle. One per app process, opened at start-up by the Dart
//! `EngineDataSource` and kept for the life of the app.

use std::path::PathBuf;
use std::sync::Arc;

use flutter_rust_bridge::frb;
use sandchart_core::{InstrumentId, Timeframe};
use sandchart_data::modules;
use sandchart_engine::{Engine, EngineError};

use crate::api::dto::{BridgeError, ChartPageDto, ConnectionDto, InstrumentDto};
use crate::frb_generated::StreamSink;
use crate::runtime::runtime;

#[frb(opaque)]
pub struct SandchartEngine {
    inner: Arc<Engine>,
}

impl SandchartEngine {
    /// The engine itself, for the `impl SandchartEngine` blocks of each work package
    /// (`api/market.rs`, `api/chart.rs`, ...). Not visible to Dart.
    #[allow(dead_code)] // used by the per-package api files as they land
    pub(crate) fn core(&self) -> &Arc<Engine> {
        &self.inner
    }

    /// Opens (or creates) the database in `data_dir`; compiled indicators are cached in
    /// `cache_dir`. Starts the module watcher and the alert service, like the desktop shell does.
    pub fn open(data_dir: String, cache_dir: Option<String>) -> Result<Self, BridgeError> {
        let data_dir = PathBuf::from(data_dir);
        std::fs::create_dir_all(&data_dir).map_err(|e| BridgeError::invalid(e.to_string()))?;
        crate::tls::use_system_roots(&data_dir);
        let cache_dir = cache_dir.map(PathBuf::from);
        let _guard = runtime().enter();
        let engine = Engine::open_modules(
            &data_dir,
            cache_dir.as_deref(),
            modules::REGISTRY,
            Arc::new(modules::providers),
        )?;
        let inner = Arc::new(engine);
        let watcher = Arc::clone(&inner);
        runtime().spawn(async move { watcher.run_modules().await });
        // The alert service watches prices and fires alerts, as in the desktop shell.
        let alerter = Arc::clone(&inner);
        runtime().spawn(async move { alerter.run_alerts().await });
        Ok(Self { inner })
    }

    /// Refreshes the instrument list of `source` (for example `binance`) from the
    /// provider. Returns how many instruments are known afterwards.
    pub fn sync_instruments(&self, source: String) -> Result<u32, BridgeError> {
        let n = runtime().block_on(self.inner.sync_instruments(&source))?;
        Ok(u32::try_from(n).unwrap_or(u32::MAX))
    }

    /// Instruments whose symbol, base or quote matches `query`, best first.
    pub fn search(&self, query: String, limit: u32) -> Result<Vec<InstrumentDto>, BridgeError> {
        Ok(self
            .inner
            .search(&query, limit as usize)?
            .into_iter()
            .map(InstrumentDto::from)
            .collect())
    }

    /// One page of candles: the newest when `before` is `None`, otherwise the page that
    /// ends just before `before` (ms). `timeframe` is a code such as `1m`, `1h` or `1d`.
    pub fn load_chart(
        &self,
        source: String,
        symbol: String,
        timeframe: String,
        before: Option<i64>,
    ) -> Result<ChartPageDto, BridgeError> {
        let tf = Timeframe::from_code(&timeframe)
            .ok_or_else(|| BridgeError::invalid(format!("unknown timeframe {timeframe:?}")))?;
        let id = InstrumentId { source, symbol };
        let page = runtime().block_on(async {
            match self.inner.load_chart(&id, tf, before).await {
                // The pair list was never synced (first start, or the last sync failed):
                // sync it now. If that fails, report why (usually no connection) rather
                // than "unknown pair", which would send the user hunting for another one.
                Err(EngineError::UnknownInstrument(_)) => {
                    self.inner.sync_instruments(&id.source).await?;
                    self.inner.load_chart(&id, tf, before).await
                }
                other => other,
            }
        })?;
        Ok(ChartPageDto {
            instrument: page.instrument.into(),
            candles: page.candles.into_iter().map(Into::into).collect(),
            at_history_start: page.at_history_start,
            warning: page.warning.map(|w| w.to_string()),
            module_off: page.module_off.map(str::to_string),
        })
    }

    /// Host names the enabled modules declare. The Dart Dio client refuses any other
    /// host (Sandchart's "no request to an undeclared host" promise).
    pub fn allowed_hosts(&self) -> Result<Vec<String>, BridgeError> {
        let modules = runtime().block_on(self.inner.modules())?;
        let mut hosts: Vec<String> = modules
            .iter()
            .filter(|m| m.enabled)
            .flat_map(|m| m.def.hosts.iter().map(|h| h.name.to_string()))
            .collect();
        hosts.sort();
        hosts.dedup();
        Ok(hosts)
    }

    /// Connection state of the live data feeds: the current state first, then every change.
    pub fn watch_connection(&self, sink: StreamSink<ConnectionDto>) {
        let mut rx = self.inner.connection();
        runtime().spawn(async move {
            let first = ConnectionDto::from(*rx.borrow_and_update());
            if sink.add(first).is_err() {
                return;
            }
            while rx.changed().await.is_ok() {
                let state = ConnectionDto::from(*rx.borrow_and_update());
                if sink.add(state).is_err() {
                    break; // the Dart stream was cancelled
                }
            }
        });
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    fn open_temp() -> (tempfile::TempDir, SandchartEngine) {
        let dir = tempfile::tempdir().unwrap();
        let engine = SandchartEngine::open(dir.path().display().to_string(), None).unwrap();
        (dir, engine)
    }

    #[test]
    fn opens_an_empty_database_offline() {
        let (_dir, engine) = open_temp();
        assert!(engine.search("BTC".into(), 10).unwrap().is_empty());
    }

    #[test]
    fn unknown_timeframe_is_refused_before_the_engine() {
        let (_dir, engine) = open_temp();
        let err = engine
            .load_chart("binance".into(), "BTCUSDT".into(), "7x".into(), None)
            .unwrap_err();
        assert_eq!(err.kind, crate::api::dto::BridgeErrorKind::InvalidInput);
    }

    #[test]
    fn allowed_hosts_are_sorted_and_unique() {
        let (_dir, engine) = open_temp();
        let hosts = engine.allowed_hosts().unwrap();
        let mut sorted = hosts.clone();
        sorted.sort();
        sorted.dedup();
        assert_eq!(hosts, sorted);
    }
}
