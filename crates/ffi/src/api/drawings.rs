//! Drawings on a chart (upstream ADR 0004): list, save and delete them, and the outcome
//! of position drawings. The engine validates and stores them; this file only converts
//! types.
//!
//! A drawing's body crosses as the JSON the core stores and desktop sends over IPC
//! (`{"kind":"trend","a":{"t":..,"p":..},...}`, camelCase fields), so the Dart side
//! parses one documented format instead of a 12-variant generated enum. Prices in it are
//! ticks at the drawing's `price_scale`.

use sandchart_core::{
    Anchor, Drawing, DrawingBody, InstrumentId, Outcome, PositionBody, Side, Status, Style,
};
use sandchart_engine::EngineError;

use crate::api::chart::parse_timeframe;
use crate::api::dto::{BridgeError, BridgeErrorKind};
use crate::api::engine::SandchartEngine;
use crate::runtime::runtime;

/// One drawing of a pair. It shows on every timeframe of that pair.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct DrawingDto {
    /// 1 to 64 characters from `A-Z`, `a-z`, `0-9`, `_` and `-`; made by the app.
    pub id: String,
    pub source: String,
    pub symbol: String,
    /// The scale of the prices in `body_json`. On save any scale is taken: the engine
    /// rescales to the pair's current tick size.
    pub price_scale: u8,
    /// The body as JSON, tagged by `kind` (see the module comment).
    pub body_json: String,
    /// Palette slot, 0 to 7.
    pub color: u8,
    /// Line width in logical px, 1 to 4.
    pub width: u8,
    pub dash: bool,
    pub locked: bool,
    /// Not painted and not hit-tested until shown again.
    pub hidden: bool,
    /// Paint order, lowest first.
    pub z: i64,
    /// Ms since the Unix epoch; set by the engine on save.
    pub updated_at: i64,
}

impl From<Drawing> for DrawingDto {
    fn from(d: Drawing) -> Self {
        Self {
            id: d.id,
            source: d.instrument.source,
            symbol: d.instrument.symbol,
            price_scale: d.price_scale,
            // A `DrawingBody` is plain data: serialising it cannot fail.
            body_json: serde_json::to_string(&d.body).unwrap_or_default(),
            color: d.style.color,
            width: d.style.width,
            dash: d.style.dash,
            locked: d.locked,
            hidden: d.hidden,
            z: d.z,
            updated_at: d.updated_at,
        }
    }
}

impl TryFrom<DrawingDto> for Drawing {
    type Error = BridgeError;

    fn try_from(d: DrawingDto) -> Result<Self, BridgeError> {
        let body: DrawingBody = serde_json::from_str(&d.body_json)
            .map_err(|e| BridgeError::invalid(format!("drawing {}: bad body: {e}", d.id)))?;
        Ok(Drawing {
            id: d.id,
            instrument: InstrumentId {
                source: d.source,
                symbol: d.symbol,
            },
            price_scale: d.price_scale,
            body,
            style: Style {
                color: d.color,
                width: d.width,
                dash: d.dash,
            },
            locked: d.locked,
            hidden: d.hidden,
            z: d.z,
            updated_at: d.updated_at,
        })
    }
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum PositionSideDto {
    Long,
    Short,
}

impl From<PositionSideDto> for Side {
    fn from(s: PositionSideDto) -> Self {
        match s {
            PositionSideDto::Long => Self::Long,
            PositionSideDto::Short => Self::Short,
        }
    }
}

/// A position drawing whose outcome is asked for. Prices are ticks at the pair's
/// current scale (as `list_drawings` returns them).
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct PositionDto {
    pub drawing_id: String,
    pub side: PositionSideDto,
    /// Ms since the Unix epoch.
    pub entry_time: i64,
    pub entry_price: i64,
    pub stop: i64,
    pub take: i64,
    /// Ms since the Unix epoch; after `entry_time`.
    pub end_time: i64,
}

impl From<PositionDto> for (String, PositionBody) {
    fn from(p: PositionDto) -> Self {
        (
            p.drawing_id,
            PositionBody {
                side: p.side.into(),
                entry: Anchor {
                    t: p.entry_time,
                    p: p.entry_price,
                },
                stop: p.stop,
                take: p.take,
                end_t: p.end_time,
            },
        )
    }
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum PositionStatusDto {
    /// Neither the stop nor the take was reached in the cached bars.
    Open,
    Take,
    Stop,
}

impl From<Status> for PositionStatusDto {
    fn from(s: Status) -> Self {
        match s {
            Status::Open => Self::Open,
            Status::Take => Self::Take,
            Status::Stop => Self::Stop,
        }
    }
}

/// What happened to a position over the cached bars of one timeframe.
#[derive(Debug, Clone, PartialEq)]
pub struct PositionOutcomeDto {
    pub drawing_id: String,
    pub status: PositionStatusDto,
    /// Open time of the bar that decided it; `None` while open.
    pub exit_time: Option<i64>,
    /// The deciding bar touched both the stop and the take: counted as a stop.
    pub ambiguous: bool,
    /// Result in R: reward over risk on a take, -1 on a stop, 0 while open.
    pub r: f64,
}

impl From<(String, Outcome)> for PositionOutcomeDto {
    fn from((drawing_id, o): (String, Outcome)) -> Self {
        Self {
            drawing_id,
            status: o.status.into(),
            exit_time: o.exit_time,
            ambiguous: o.ambiguous,
            r: o.r,
        }
    }
}

/// Drawing rule errors are the caller's input; everything else maps as usual.
fn drawing_error(e: EngineError) -> BridgeError {
    match e {
        EngineError::Drawing(message) => BridgeError {
            kind: BridgeErrorKind::InvalidInput,
            message,
        },
        e => e.into(),
    }
}

impl SandchartEngine {
    /// The drawings of a pair in paint order, at the pair's current price scale. Ones
    /// that cannot be shown (a kind from a newer version, prices that no longer fit the
    /// tick size) are left out but stay stored.
    pub fn list_drawings(
        &self,
        source: String,
        symbol: String,
    ) -> Result<Vec<DrawingDto>, BridgeError> {
        let id = InstrumentId { source, symbol };
        let list = runtime()
            .block_on(self.core().drawings(&id))
            .map_err(drawing_error)?;
        Ok(list.into_iter().map(DrawingDto::from).collect())
    }

    /// Validates and stores drawings (new ones or replacements by id) in one write: all
    /// or none. Returns them as saved, rescaled to the pair's tick size and with
    /// `updated_at` set, in the order given. Refused (`InvalidInput`) for a broken rule,
    /// an unknown pair or more than a pair can hold.
    pub fn save_drawings(&self, drawings: Vec<DrawingDto>) -> Result<Vec<DrawingDto>, BridgeError> {
        let list = drawings
            .into_iter()
            .map(Drawing::try_from)
            .collect::<Result<Vec<_>, _>>()?;
        let saved = runtime()
            .block_on(self.core().save_drawings(list))
            .map_err(drawing_error)?;
        Ok(saved.into_iter().map(DrawingDto::from).collect())
    }

    /// Removes drawings, and the alerts that follow them, in one write. Unknown ids are
    /// not an error; a malformed one is `InvalidInput`.
    pub fn delete_drawings(&self, ids: Vec<String>) -> Result<(), BridgeError> {
        runtime()
            .block_on(self.core().delete_drawings(ids))
            .map_err(drawing_error)
    }

    /// The outcome of each position over the cached bars of `timeframe`, in the order
    /// given. While a replay of the pair and timeframe is open only its revealed bars
    /// count.
    pub fn position_outcomes(
        &self,
        source: String,
        symbol: String,
        timeframe: String,
        positions: Vec<PositionDto>,
    ) -> Result<Vec<PositionOutcomeDto>, BridgeError> {
        let tf = parse_timeframe(&timeframe)?;
        let id = InstrumentId { source, symbol };
        let positions = positions.into_iter().map(Into::into).collect();
        let outcomes = runtime()
            .block_on(self.core().position_outcomes(&id, tf, positions))
            .map_err(drawing_error)?;
        Ok(outcomes.into_iter().map(PositionOutcomeDto::from).collect())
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

    fn dto(id: &str, body_json: &str) -> DrawingDto {
        DrawingDto {
            id: id.into(),
            source: "binance".into(),
            symbol: "BTCUSDT".into(),
            price_scale: 2,
            body_json: body_json.into(),
            color: 3,
            width: 2,
            dash: true,
            locked: false,
            hidden: true,
            z: 7,
            updated_at: 0,
        }
    }

    const TREND: &str = r#"{"kind":"trend","a":{"t":1000,"p":4250012},"b":{"t":2000,"p":9007199254740991},"extendLeft":false,"extendRight":true}"#;

    #[test]
    fn a_dto_converts_to_a_drawing_and_back_without_losing_ticks() {
        let d = Drawing::try_from(dto("d-1", TREND)).unwrap();
        assert_eq!(
            d.body,
            DrawingBody::Trend {
                a: Anchor {
                    t: 1000,
                    p: 4_250_012
                },
                b: Anchor {
                    t: 2000,
                    p: 9_007_199_254_740_991
                },
                extend_left: false,
                extend_right: true,
                log: false,
            }
        );
        assert_eq!(d.instrument.symbol, "BTCUSDT");
        assert_eq!(
            d.style,
            Style {
                color: 3,
                width: 2,
                dash: true
            }
        );
        assert!(d.hidden && !d.locked);
        assert_eq!(d.z, 7);
        // Back: the same JSON the store and desktop use.
        let back = DrawingDto::from(d);
        assert_eq!(back, dto("d-1", TREND));
    }

    #[test]
    fn every_kind_of_the_shared_fixture_crosses_the_bridge() {
        let text = include_str!(
            "../../../../third_party/sandchart/crates/core/tests/fixtures/drawings_valid.json"
        );
        let cases: serde_json::Value = serde_json::from_str(text).unwrap();
        let mut kinds = std::collections::BTreeSet::new();
        for case in cases["cases"].as_array().unwrap() {
            let body = &case["drawing"]["body"];
            let json = body.to_string();
            let d = Drawing::try_from(dto("d", &json)).unwrap();
            let again: serde_json::Value =
                serde_json::from_str(&DrawingDto::from(d).body_json).unwrap();
            assert_eq!(&again, body, "round trip of {json}");
            kinds.insert(body["kind"].as_str().unwrap().to_owned());
        }
        assert!(kinds.len() >= 12, "fixture kinds: {kinds:?}");
    }

    #[test]
    fn a_bad_body_is_invalid_input() {
        for body in [r#"{"kind":"spiral"}"#, "not json", r#"{"kind":"hline"}"#] {
            let err = Drawing::try_from(dto("d", body)).unwrap_err();
            assert_eq!(err.kind, BridgeErrorKind::InvalidInput, "{body}");
        }
    }

    #[test]
    fn a_new_database_lists_no_drawings_of_a_known_pair_or_refuses_an_unknown_one() {
        let (_dir, engine) = open_temp();
        // The pair was never synced: the engine does not know it.
        let err = engine
            .list_drawings("binance".into(), "BTCUSDT".into())
            .unwrap_err();
        assert_eq!(err.kind, BridgeErrorKind::InvalidInput);
    }

    #[test]
    fn saving_on_a_pair_never_synced_is_refused() {
        let (_dir, engine) = open_temp();
        let err = engine
            .save_drawings(vec![dto("d1", r#"{"kind":"hline","p":5}"#)])
            .unwrap_err();
        assert_eq!(err.kind, BridgeErrorKind::InvalidInput);
    }

    #[test]
    fn saving_and_deleting_nothing_is_fine() {
        let (_dir, engine) = open_temp();
        assert!(engine.save_drawings(vec![]).unwrap().is_empty());
        engine.delete_drawings(vec![]).unwrap();
        engine.delete_drawings(vec!["missing".into()]).unwrap();
    }

    #[test]
    fn a_bad_id_is_invalid_input() {
        let (_dir, engine) = open_temp();
        let err = engine.delete_drawings(vec!["not ok!".into()]).unwrap_err();
        assert_eq!(err.kind, BridgeErrorKind::InvalidInput);
        assert!(err.message.contains("drawing id"), "{}", err.message);
    }

    fn long() -> PositionDto {
        PositionDto {
            drawing_id: "p1".into(),
            side: PositionSideDto::Long,
            entry_time: 1_000,
            entry_price: 10_000,
            stop: 9_000,
            take: 12_000,
            end_time: 5_000,
        }
    }

    #[test]
    fn a_position_converts_every_field() {
        let (id, body) = long().into();
        assert_eq!(id, "p1");
        assert_eq!(
            body,
            PositionBody {
                side: Side::Long,
                entry: Anchor {
                    t: 1_000,
                    p: 10_000
                },
                stop: 9_000,
                take: 12_000,
                end_t: 5_000,
            }
        );
    }

    #[test]
    fn a_position_with_no_cached_bars_is_open() {
        let (_dir, engine) = open_temp();
        let out = engine
            .position_outcomes(
                "binance".into(),
                "BTCUSDT".into(),
                "1h".into(),
                vec![long()],
            )
            .unwrap();
        assert_eq!(
            out,
            vec![PositionOutcomeDto {
                drawing_id: "p1".into(),
                status: PositionStatusDto::Open,
                exit_time: None,
                ambiguous: false,
                r: 0.0,
            }]
        );
    }

    #[test]
    fn a_broken_position_or_timeframe_is_invalid_input() {
        let (_dir, engine) = open_temp();
        let broken = PositionDto {
            stop: 11_000,
            ..long()
        };
        let err = engine
            .position_outcomes(
                "binance".into(),
                "BTCUSDT".into(),
                "1h".into(),
                vec![broken],
            )
            .unwrap_err();
        assert_eq!(err.kind, BridgeErrorKind::InvalidInput);
        assert!(err.message.contains("p1"), "{}", err.message);
        let err = engine
            .position_outcomes("binance".into(), "BTCUSDT".into(), "7x".into(), vec![])
            .unwrap_err();
        assert_eq!(err.kind, BridgeErrorKind::InvalidInput);
    }

    #[test]
    fn outcomes_convert_every_field() {
        let o = PositionOutcomeDto::from((
            "p".into(),
            Outcome {
                status: Status::Stop,
                exit_time: Some(9),
                ambiguous: true,
                r: -1.0,
            },
        ));
        assert_eq!(o.status, PositionStatusDto::Stop);
        assert_eq!(o.exit_time, Some(9));
        assert!(o.ambiguous);
        assert_eq!(o.r, -1.0);
    }

    #[test]
    fn drawing_rule_errors_are_invalid_input() {
        let e = drawing_error(EngineError::Drawing("too many".into()));
        assert_eq!(e.kind, BridgeErrorKind::InvalidInput);
        assert_eq!(e.message, "too many");
    }
}
