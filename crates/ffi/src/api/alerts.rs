//! Price and line alerts (upstream ADR 0007). The engine stores them, arms them and
//! evaluates them on every live update; this file only converts types.
//!
//! An alert's prices are ticks at its `price_scale`. A new alert may come at any scale
//! (for example the number of decimals the user typed): the engine rescales it to the
//! instrument's tick size when it stores it.

use sandchart_core::InstrumentId;
use sandchart_core::alert::{Alert, AlertKind, Direction};
use sandchart_engine::{AlertEvent, EngineError};
use tokio::sync::broadcast::error::RecvError;

use crate::api::dto::{BridgeError, BridgeErrorKind};
use crate::api::engine::SandchartEngine;
use crate::frb_generated::StreamSink;
use crate::runtime::runtime;

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum AlertDirectionDto {
    /// The price moves from below the level to it or above it.
    Above,
    /// The price moves from above the level to it or below it.
    Below,
    /// Either way.
    Cross,
}

impl From<Direction> for AlertDirectionDto {
    fn from(d: Direction) -> Self {
        match d {
            Direction::Above => Self::Above,
            Direction::Below => Self::Below,
            Direction::Cross => Self::Cross,
        }
    }
}

impl From<AlertDirectionDto> for Direction {
    fn from(d: AlertDirectionDto) -> Self {
        match d {
            AlertDirectionDto::Above => Self::Above,
            AlertDirectionDto::Below => Self::Below,
            AlertDirectionDto::Cross => Self::Cross,
        }
    }
}

/// What an alert watches: exactly one of `price` (ticks at the alert's `price_scale`)
/// and `drawing_id` (an `hline`, `hray`, `trend` or `channel` drawing of the same pair).
/// A struct, not a data enum, so the Dart side needs no `freezed`.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct AlertKindDto {
    pub price: Option<i64>,
    pub drawing_id: Option<String>,
}

impl From<AlertKind> for AlertKindDto {
    fn from(k: AlertKind) -> Self {
        match k {
            AlertKind::Price { price } => Self {
                price: Some(price),
                drawing_id: None,
            },
            AlertKind::Drawing { drawing_id } => Self {
                price: None,
                drawing_id: Some(drawing_id),
            },
        }
    }
}

impl TryFrom<AlertKindDto> for AlertKind {
    type Error = BridgeError;

    fn try_from(k: AlertKindDto) -> Result<Self, BridgeError> {
        match (k.price, k.drawing_id) {
            (Some(price), None) => Ok(Self::Price { price }),
            (None, Some(drawing_id)) => Ok(Self::Drawing { drawing_id }),
            _ => Err(BridgeError::invalid(
                "an alert watches either a price or a drawing",
            )),
        }
    }
}

/// A stored alert, at its instrument's current price scale.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct AlertDto {
    pub id: String,
    pub source: String,
    pub symbol: String,
    pub price_scale: u8,
    pub kind: AlertKindDto,
    pub direction: AlertDirectionDto,
    /// False once it fired; re-arming sets it again.
    pub active: bool,
    /// Ms since the Unix epoch.
    pub created_at: i64,
    pub triggered_at: Option<i64>,
    /// Ticks at `price_scale`.
    pub triggered_price: Option<i64>,
}

impl From<Alert> for AlertDto {
    fn from(a: Alert) -> Self {
        Self {
            id: a.id,
            source: a.instrument.source,
            symbol: a.instrument.symbol,
            price_scale: a.price_scale,
            kind: a.kind.into(),
            direction: a.direction.into(),
            active: a.active,
            created_at: a.created_at,
            triggered_at: a.triggered_at,
            triggered_price: a.triggered_price,
        }
    }
}

/// A new alert, or a replacement of the one with the same `id`. The engine sets
/// `active`, `created_at` and clears the trigger.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct NewAlertDto {
    /// 1 to 64 characters from `A-Z`, `a-z`, `0-9`, `_` and `-`; made by the app.
    pub id: String,
    pub source: String,
    pub symbol: String,
    /// The scale of `kind`'s price; any scale, the engine rescales it.
    pub price_scale: u8,
    pub kind: AlertKindDto,
    pub direction: AlertDirectionDto,
}

impl TryFrom<NewAlertDto> for Alert {
    type Error = BridgeError;

    fn try_from(n: NewAlertDto) -> Result<Self, BridgeError> {
        Ok(Alert {
            id: n.id,
            instrument: InstrumentId {
                source: n.source,
                symbol: n.symbol,
            },
            price_scale: n.price_scale,
            kind: n.kind.try_into()?,
            direction: n.direction.into(),
            active: true,
            created_at: 0,
            triggered_at: None,
            triggered_price: None,
        })
    }
}

/// One alert event: `fired` is set when an alert fired (it is stored as inactive with
/// when and at what price); `None` means alerts were added, changed or removed (also by
/// another process or by deleting a drawing), so read the list again.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct AlertEventDto {
    pub fired: Option<AlertDto>,
}

/// Alert rule errors are the caller's input; everything else maps as usual.
fn alert_error(e: EngineError) -> BridgeError {
    match e {
        EngineError::Alert(message) => BridgeError {
            kind: BridgeErrorKind::InvalidInput,
            message,
        },
        e => e.into(),
    }
}

impl SandchartEngine {
    /// Every alert, oldest first.
    pub fn list_alerts(&self) -> Result<Vec<AlertDto>, BridgeError> {
        let alerts = runtime()
            .block_on(self.core().alerts())
            .map_err(alert_error)?;
        Ok(alerts.into_iter().map(AlertDto::from).collect())
    }

    /// Validates, stores and arms an alert. Refused (`InvalidInput`) for an unknown pair,
    /// a bad id, a line alert on a missing drawing, or past the engine's caps.
    pub fn set_alert(&self, alert: NewAlertDto) -> Result<AlertDto, BridgeError> {
        let alert = Alert::try_from(alert)?;
        let saved = runtime()
            .block_on(self.core().set_alert(alert))
            .map_err(alert_error)?;
        Ok(saved.into())
    }

    /// Arms a fired alert again; it fires on the next crossing from now on.
    pub fn rearm_alert(&self, id: String) -> Result<AlertDto, BridgeError> {
        let saved = runtime()
            .block_on(self.core().rearm_alert(&id))
            .map_err(alert_error)?;
        Ok(saved.into())
    }

    pub fn delete_alert(&self, id: String) -> Result<(), BridgeError> {
        runtime()
            .block_on(self.core().delete_alert(&id))
            .map_err(alert_error)
    }

    /// Alert events until Dart cancels. A receiver that fell behind gets one event with
    /// no `fired` for what it missed, so the list is read again.
    pub fn watch_alerts(&self, sink: StreamSink<AlertEventDto>) {
        let mut rx = self.core().alert_events();
        runtime().spawn(async move {
            loop {
                let event = match rx.recv().await {
                    Ok(AlertEvent::Fired(a)) => AlertEventDto {
                        fired: Some(a.into()),
                    },
                    Ok(AlertEvent::Changed) | Err(RecvError::Lagged(_)) => {
                        AlertEventDto { fired: None }
                    }
                    Err(RecvError::Closed) => break,
                };
                if sink.add(event).is_err() {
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

    fn new_alert(id: &str) -> NewAlertDto {
        NewAlertDto {
            id: id.into(),
            source: "binance".into(),
            symbol: "BTCUSDT".into(),
            price_scale: 1,
            kind: AlertKindDto {
                price: Some(425_005),
                drawing_id: None,
            },
            direction: AlertDirectionDto::Above,
        }
    }

    #[test]
    fn a_new_database_has_no_alerts() {
        let (_dir, engine) = open_temp();
        assert!(engine.list_alerts().unwrap().is_empty());
    }

    #[test]
    fn an_alert_on_a_pair_never_synced_is_refused() {
        let (_dir, engine) = open_temp();
        let err = engine.set_alert(new_alert("a1")).unwrap_err();
        assert_eq!(err.kind, BridgeErrorKind::InvalidInput);
        assert!(engine.list_alerts().unwrap().is_empty());
    }

    #[test]
    fn a_bad_id_is_invalid_input() {
        let (_dir, engine) = open_temp();
        let err = engine.set_alert(new_alert("not ok!")).unwrap_err();
        assert_eq!(err.kind, BridgeErrorKind::InvalidInput);
        assert!(err.message.contains("alert id"));
        let err = engine.delete_alert("not ok!".into()).unwrap_err();
        assert_eq!(err.kind, BridgeErrorKind::InvalidInput);
    }

    #[test]
    fn rearming_a_missing_alert_is_invalid_input() {
        let (_dir, engine) = open_temp();
        let err = engine.rearm_alert("nope".into()).unwrap_err();
        assert_eq!(err.kind, BridgeErrorKind::InvalidInput);
    }

    #[test]
    fn deleting_a_missing_alert_is_fine() {
        let (_dir, engine) = open_temp();
        engine.delete_alert("nope".into()).unwrap();
    }

    #[test]
    fn new_alert_converts_without_losing_ticks() {
        let a = Alert::try_from(NewAlertDto {
            kind: AlertKindDto {
                price: Some(9_007_199_254_740_991),
                drawing_id: None,
            },
            direction: AlertDirectionDto::Cross,
            ..new_alert("a1")
        })
        .unwrap();
        assert_eq!(
            a.kind,
            AlertKind::Price {
                price: 9_007_199_254_740_991
            }
        );
        assert_eq!(a.direction, Direction::Cross);
        assert_eq!(a.instrument.symbol, "BTCUSDT");
        assert_eq!(a.price_scale, 1);
    }

    #[test]
    fn stored_alert_converts_every_field() {
        let a = Alert {
            id: "a1".into(),
            instrument: InstrumentId {
                source: "binance".into(),
                symbol: "ETHUSDT".into(),
            },
            price_scale: 2,
            kind: AlertKind::Drawing {
                drawing_id: "d7".into(),
            },
            direction: Direction::Below,
            active: false,
            created_at: 1_700_000_000_000,
            triggered_at: Some(1_700_000_060_000),
            triggered_price: Some(312_345),
        };
        let dto = AlertDto::from(a);
        assert_eq!(
            dto,
            AlertDto {
                id: "a1".into(),
                source: "binance".into(),
                symbol: "ETHUSDT".into(),
                price_scale: 2,
                kind: AlertKindDto {
                    price: None,
                    drawing_id: Some("d7".into()),
                },
                direction: AlertDirectionDto::Below,
                active: false,
                created_at: 1_700_000_000_000,
                triggered_at: Some(1_700_000_060_000),
                triggered_price: Some(312_345),
            }
        );
    }

    #[test]
    fn a_kind_needs_exactly_one_target() {
        for kind in [
            AlertKindDto {
                price: None,
                drawing_id: None,
            },
            AlertKindDto {
                price: Some(1),
                drawing_id: Some("d1".into()),
            },
        ] {
            let err = AlertKind::try_from(kind).unwrap_err();
            assert_eq!(err.kind, BridgeErrorKind::InvalidInput);
        }
        let line = AlertKindDto {
            price: None,
            drawing_id: Some("d1".into()),
        };
        assert_eq!(
            AlertKind::try_from(line).unwrap(),
            AlertKind::Drawing {
                drawing_id: "d1".into()
            }
        );
    }

    #[test]
    fn directions_round_trip() {
        for d in [Direction::Above, Direction::Below, Direction::Cross] {
            assert_eq!(Direction::from(AlertDirectionDto::from(d)), d);
        }
    }

    #[test]
    fn alert_rule_errors_are_invalid_input() {
        let e = alert_error(EngineError::Alert("too many".into()));
        assert_eq!(e.kind, BridgeErrorKind::InvalidInput);
        assert_eq!(e.message, "too many");
    }
}
