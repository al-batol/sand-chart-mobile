//! Indicators (upstream M4): the built-in and installed WebAssembly modules, the chart's
//! indicator instances and their computed series. The engine loads, sandboxes, stores
//! and computes them; this file only converts types.
//!
//! Every type is a flat struct or a plain enum, so the generated Dart needs no `freezed`.

use std::collections::HashMap;

use sandchart_core::{InstrumentId, Timeframe};
use sandchart_engine::{FailedIndicator, IndicatorInfo, IndicatorList, Inspection, Instance};
use sandchart_engine::{InstanceResult, MAX_INDICATOR_BARS};
use sandchart_indicators::{
    Marker, MarkerShape, Meta, Pane, ParamKind, ParamSpec, ParamValue, SeriesData, SeriesKind,
    SeriesOut, SeriesSpec,
};

use crate::api::dto::BridgeError;
use crate::api::engine::SandchartEngine;
use crate::runtime::runtime;

/// The largest module file the app sends; the engine refuses bigger ones anyway.
pub const MAX_MODULE_BYTES: u32 = 16 * 1024 * 1024;

/// The type of a parameter.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum ParamKindDto {
    Int,
    Float,
    Boolean,
    Choice,
}

/// A parameter value: `kind` says which one field is set.
#[derive(Debug, Clone, PartialEq)]
pub struct ParamValueDto {
    pub kind: ParamKindDto,
    pub int_value: Option<i64>,
    pub float_value: Option<f64>,
    pub bool_value: Option<bool>,
    pub choice_value: Option<String>,
}

impl From<ParamValue> for ParamValueDto {
    fn from(v: ParamValue) -> Self {
        let empty = |kind| Self {
            kind,
            int_value: None,
            float_value: None,
            bool_value: None,
            choice_value: None,
        };
        match v {
            ParamValue::Int(i) => Self {
                int_value: Some(i),
                ..empty(ParamKindDto::Int)
            },
            ParamValue::Float(f) => Self {
                float_value: Some(f),
                ..empty(ParamKindDto::Float)
            },
            ParamValue::Boolean(b) => Self {
                bool_value: Some(b),
                ..empty(ParamKindDto::Boolean)
            },
            ParamValue::Choice(c) => Self {
                choice_value: Some(c),
                ..empty(ParamKindDto::Choice)
            },
        }
    }
}

impl TryFrom<ParamValueDto> for ParamValue {
    type Error = BridgeError;

    fn try_from(v: ParamValueDto) -> Result<Self, BridgeError> {
        let missing = || BridgeError::invalid(format!("a {:?} parameter has no value", v.kind));
        Ok(match v.kind {
            ParamKindDto::Int => Self::Int(v.int_value.ok_or_else(missing)?),
            ParamKindDto::Float => Self::Float(v.float_value.ok_or_else(missing)?),
            ParamKindDto::Boolean => Self::Boolean(v.bool_value.ok_or_else(missing)?),
            ParamKindDto::Choice => Self::Choice(v.choice_value.clone().ok_or_else(missing)?),
        })
    }
}

/// One parameter the user can set. `min`/`max` are set for `Int` (as `*_int`) and
/// `Float` (as `*_float`); `choices` for `Choice`.
#[derive(Debug, Clone, PartialEq)]
pub struct ParamSpecDto {
    pub id: String,
    pub label: String,
    pub kind: ParamKindDto,
    pub min_int: Option<i64>,
    pub max_int: Option<i64>,
    pub min_float: Option<f64>,
    pub max_float: Option<f64>,
    pub choices: Vec<String>,
    pub default_value: ParamValueDto,
}

impl From<ParamSpec> for ParamSpecDto {
    fn from(p: ParamSpec) -> Self {
        let mut dto = Self {
            id: p.id,
            label: p.label,
            kind: ParamKindDto::Boolean,
            min_int: None,
            max_int: None,
            min_float: None,
            max_float: None,
            choices: Vec::new(),
            default_value: p.default.into(),
        };
        match p.kind {
            ParamKind::Int { min, max } => {
                dto.kind = ParamKindDto::Int;
                dto.min_int = Some(min);
                dto.max_int = Some(max);
            }
            ParamKind::Float { min, max } => {
                dto.kind = ParamKindDto::Float;
                dto.min_float = Some(min);
                dto.max_float = Some(max);
            }
            ParamKind::Boolean => {}
            ParamKind::Choice(choices) => {
                dto.kind = ParamKindDto::Choice;
                dto.choices = choices;
            }
        }
        dto
    }
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum SeriesKindDto {
    Line,
    Histogram,
    Markers,
    /// A fill between the line series `band_from` and `band_to` of the same module.
    Band,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum PaneDto {
    /// Over the candles.
    Price,
    /// In a pane of its own under the chart.
    Own,
}

/// One output series a module declares. `color` is a palette slot, 0..=7.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct SeriesSpecDto {
    pub id: String,
    pub label: String,
    pub kind: SeriesKindDto,
    pub band_from: Option<String>,
    pub band_to: Option<String>,
    pub pane: PaneDto,
    pub color: u8,
}

impl From<SeriesSpec> for SeriesSpecDto {
    fn from(s: SeriesSpec) -> Self {
        let (kind, band_from, band_to) = match s.kind {
            SeriesKind::Line => (SeriesKindDto::Line, None, None),
            SeriesKind::Histogram => (SeriesKindDto::Histogram, None, None),
            SeriesKind::Markers => (SeriesKindDto::Markers, None, None),
            SeriesKind::Band(a, b) => (SeriesKindDto::Band, Some(a), Some(b)),
        };
        Self {
            id: s.id,
            label: s.label,
            kind,
            band_from,
            band_to,
            pane: match s.pane {
                Pane::Price => PaneDto::Price,
                Pane::Own => PaneDto::Own,
            },
            color: s.color,
        }
    }
}

/// What a module declares about itself.
#[derive(Debug, Clone, PartialEq)]
pub struct IndicatorMetaDto {
    pub id: String,
    pub name: String,
    pub version: String,
    pub description: String,
    pub params: Vec<ParamSpecDto>,
    pub series: Vec<SeriesSpecDto>,
}

impl From<Meta> for IndicatorMetaDto {
    fn from(m: Meta) -> Self {
        Self {
            id: m.id,
            name: m.name,
            version: m.version,
            description: m.description,
            params: m.params.into_iter().map(Into::into).collect(),
            series: m.series.into_iter().map(Into::into).collect(),
        }
    }
}

/// An indicator the user can add to the chart.
#[derive(Debug, Clone, PartialEq)]
pub struct IndicatorInfoDto {
    pub meta: IndicatorMetaDto,
    pub builtin: bool,
    /// The module changed earlier values when later bars arrived (checked at install).
    pub repaints: bool,
}

impl From<IndicatorInfo> for IndicatorInfoDto {
    fn from(i: IndicatorInfo) -> Self {
        Self {
            meta: i.meta.into(),
            builtin: i.builtin,
            repaints: i.repaints,
        }
    }
}

/// A module that could not be loaded; its chart instances come back once it loads.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct FailedIndicatorDto {
    pub id: String,
    pub builtin: bool,
    pub error: String,
}

impl From<FailedIndicator> for FailedIndicatorDto {
    fn from(f: FailedIndicator) -> Self {
        Self {
            id: f.id,
            builtin: f.builtin,
            error: f.error,
        }
    }
}

/// Built-ins first (fixed order), then installed ones by name; the modules that failed
/// to load; and why the indicator service could not work at all, if it could not.
#[derive(Debug, Clone, PartialEq)]
pub struct IndicatorListDto {
    pub indicators: Vec<IndicatorInfoDto>,
    pub failed: Vec<FailedIndicatorDto>,
    pub error: Option<String>,
}

impl From<IndicatorList> for IndicatorListDto {
    fn from(l: IndicatorList) -> Self {
        Self {
            indicators: l.indicators.into_iter().map(Into::into).collect(),
            failed: l.failed.into_iter().map(Into::into).collect(),
            error: l.error,
        }
    }
}

/// A checked module file that is not installed yet.
#[derive(Debug, Clone, PartialEq)]
pub struct InspectionDto {
    pub meta: IndicatorMetaDto,
    /// The installed version of the same id, which installing would replace.
    pub replaces: Option<String>,
}

impl From<Inspection> for InspectionDto {
    fn from(i: Inspection) -> Self {
        Self {
            meta: i.meta.into(),
            replaces: i.replaces,
        }
    }
}

#[derive(Debug, Clone, PartialEq)]
pub struct NamedParamDto {
    pub name: String,
    pub value: ParamValueDto,
}

/// The palette slot of one series of an instance.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct SeriesColorDto {
    pub series: String,
    pub color: u8,
}

/// One indicator on the chart. `instance` ids are made by the app.
#[derive(Debug, Clone, PartialEq)]
pub struct IndicatorInstanceDto {
    pub instance: String,
    pub module_id: String,
    pub params: Vec<NamedParamDto>,
    /// Sorted by series id.
    pub colors: Vec<SeriesColorDto>,
    pub hidden: bool,
}

impl From<Instance> for IndicatorInstanceDto {
    fn from(i: Instance) -> Self {
        let mut colors: Vec<SeriesColorDto> = i
            .colors
            .into_iter()
            .map(|(series, color)| SeriesColorDto { series, color })
            .collect();
        colors.sort_by(|a, b| a.series.cmp(&b.series));
        Self {
            instance: i.instance,
            module_id: i.module_id,
            params: i
                .params
                .into_iter()
                .map(|(name, value)| NamedParamDto {
                    name,
                    value: value.into(),
                })
                .collect(),
            colors,
            hidden: i.hidden,
        }
    }
}

impl TryFrom<IndicatorInstanceDto> for Instance {
    type Error = BridgeError;

    fn try_from(i: IndicatorInstanceDto) -> Result<Self, BridgeError> {
        if i.instance.is_empty() {
            return Err(BridgeError::invalid("an indicator instance needs an id"));
        }
        let params = i
            .params
            .into_iter()
            .map(|p| Ok((p.name, ParamValue::try_from(p.value)?)))
            .collect::<Result<Vec<_>, BridgeError>>()?;
        let colors: HashMap<String, u8> =
            i.colors.into_iter().map(|c| (c.series, c.color)).collect();
        Ok(Self {
            instance: i.instance,
            module_id: i.module_id,
            params,
            colors,
            hidden: i.hidden,
        })
    }
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum MarkerShapeDto {
    Up,
    Down,
    Dot,
}

/// A mark at one bar: `index` counts from the result's `first_time` bar.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct MarkerDto {
    pub index: u32,
    pub shape: MarkerShapeDto,
    pub text: Option<String>,
}

impl From<Marker> for MarkerDto {
    fn from(m: Marker) -> Self {
        Self {
            index: m.index,
            shape: match m.shape {
                MarkerShape::Up => MarkerShapeDto::Up,
                MarkerShape::Down => MarkerShapeDto::Down,
                MarkerShape::Dot => MarkerShapeDto::Dot,
            },
            text: m.text,
        }
    }
}

/// One computed series: `values` (one per bar, NaN for a gap; empty for a band) or
/// `markers`, never both.
#[derive(Debug, Clone, PartialEq)]
pub struct SeriesOutDto {
    pub id: String,
    pub values: Vec<f64>,
    pub markers: Vec<MarkerDto>,
}

impl From<SeriesOut> for SeriesOutDto {
    fn from(s: SeriesOut) -> Self {
        let (values, markers) = match s.data {
            SeriesData::Values(v) => (v, Vec::new()),
            SeriesData::Markers(m) => (Vec::new(), m.into_iter().map(Into::into).collect()),
        };
        Self {
            id: s.id,
            values,
            markers,
        }
    }
}

/// The result of one visible instance. With `error` set the module failed and the other
/// fields are empty. Values cover the bars from `first_time` to `last_time` (open times).
#[derive(Debug, Clone, PartialEq)]
pub struct IndicatorResultDto {
    pub instance: String,
    pub error: Option<String>,
    pub first_time: i64,
    pub last_time: i64,
    pub series: Vec<SeriesOutDto>,
    pub log: String,
}

impl From<InstanceResult> for IndicatorResultDto {
    fn from(r: InstanceResult) -> Self {
        match r.result {
            Ok(c) => Self {
                instance: r.instance,
                error: None,
                first_time: c.first_time,
                last_time: c.last_time,
                series: c.series.into_iter().map(Into::into).collect(),
                log: c.log,
            },
            Err(error) => Self {
                instance: r.instance,
                error: Some(error),
                first_time: 0,
                last_time: 0,
                series: Vec::new(),
                log: String::new(),
            },
        }
    }
}

fn check_size(bytes: &[u8]) -> Result<(), BridgeError> {
    if bytes.len() > MAX_MODULE_BYTES as usize {
        return Err(BridgeError::invalid(format!(
            "the indicator file is {} bytes; the limit is {MAX_MODULE_BYTES}",
            bytes.len()
        )));
    }
    Ok(())
}

impl SandchartEngine {
    /// Every indicator that can be added, the ones that failed to load, and the service error.
    pub fn indicators(&self) -> IndicatorListDto {
        runtime().block_on(self.core().indicators()).into()
    }

    /// Checks a `.wasm` indicator file without installing it.
    pub fn inspect_indicator(&self, bytes: Vec<u8>) -> Result<InspectionDto, BridgeError> {
        check_size(&bytes)?;
        Ok(runtime()
            .block_on(self.core().inspect_indicator(&bytes))?
            .into())
    }

    /// Installs a `.wasm` indicator file (replacing an installed one with the same id)
    /// after the repaint check on sample bars.
    pub fn install_indicator(&self, bytes: Vec<u8>) -> Result<IndicatorInfoDto, BridgeError> {
        check_size(&bytes)?;
        Ok(runtime()
            .block_on(self.core().install_indicator(bytes))?
            .into())
    }

    /// Uninstalls an installed indicator and removes its chart instances.
    pub fn remove_indicator(&self, id: String) -> Result<(), BridgeError> {
        Ok(runtime().block_on(self.core().remove_indicator(&id))?)
    }

    /// The chart's indicators in order, parameters resolved against their module.
    pub fn chart_indicators(&self) -> Result<Vec<IndicatorInstanceDto>, BridgeError> {
        Ok(runtime()
            .block_on(self.core().chart_indicators())?
            .into_iter()
            .map(Into::into)
            .collect())
    }

    /// Replaces the chart's indicators, keeping their order.
    pub fn set_chart_indicators(
        &self,
        items: Vec<IndicatorInstanceDto>,
    ) -> Result<(), BridgeError> {
        let items = items
            .into_iter()
            .map(Instance::try_from)
            .collect::<Result<Vec<_>, _>>()?;
        Ok(runtime().block_on(self.core().set_chart_indicators(items))?)
    }

    /// Computes every visible chart indicator over the cached bars of the pair (the
    /// newest `MAX_INDICATOR_BARS`) and returns the bars with `open_time >= from_time`.
    pub fn compute_indicators(
        &self,
        source: String,
        symbol: String,
        timeframe: String,
        from_time: i64,
    ) -> Result<Vec<IndicatorResultDto>, BridgeError> {
        let tf = Timeframe::from_code(&timeframe)
            .ok_or_else(|| BridgeError::invalid(format!("unknown timeframe {timeframe:?}")))?;
        let id = InstrumentId { source, symbol };
        Ok(runtime()
            .block_on(self.core().compute_indicators(&id, tf, from_time))?
            .into_iter()
            .map(Into::into)
            .collect())
    }

    /// How many of the newest cached bars an indicator sees at most.
    #[flutter_rust_bridge::frb(sync)]
    pub fn max_indicator_bars(&self) -> u32 {
        u32::try_from(MAX_INDICATOR_BARS).unwrap_or(u32::MAX)
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::api::dto::BridgeErrorKind;
    use sandchart_core::{Candle, Instrument};
    use sandchart_store::Store;

    const T0: i64 = 1_700_000_000_000;
    const HOUR: i64 = 3_600_000;

    fn open_temp() -> (tempfile::TempDir, SandchartEngine) {
        let dir = tempfile::tempdir().unwrap();
        let engine = SandchartEngine::open(dir.path().display().to_string(), None).unwrap();
        (dir, engine)
    }

    /// An engine whose database holds `closes` (whole units, price scale 2) as 1h
    /// candles of `binance/TESTUSDT`.
    fn open_seeded(closes: &[i64]) -> (tempfile::TempDir, SandchartEngine) {
        let dir = tempfile::tempdir().unwrap();
        {
            let mut store = Store::open(&dir.path().join("sandchart.db")).unwrap();
            let inst = Instrument {
                id: InstrumentId {
                    source: "binance".into(),
                    symbol: "TESTUSDT".into(),
                },
                base: "TEST".into(),
                quote: "USDT".into(),
                price_scale: 2,
                qty_scale: 0,
            };
            store
                .upsert_instruments(std::slice::from_ref(&inst))
                .unwrap();
            let candles: Vec<Candle> = closes
                .iter()
                .zip(0i64..)
                .map(|(&c, i)| Candle {
                    open_time: T0 + i * HOUR,
                    open: c * 100,
                    high: c * 100,
                    low: c * 100,
                    close: c * 100,
                    volume: 1,
                })
                .collect();
            store
                .upsert_candles(&inst.id, Timeframe::H1, &candles)
                .unwrap();
        }
        let engine = SandchartEngine::open(dir.path().display().to_string(), None).unwrap();
        (dir, engine)
    }

    fn testguest(name: &str) -> Vec<u8> {
        let path = format!(
            "{}/../../third_party/sandchart/indicators/target/wasm32-wasip2/release/testguest_{name}.wasm",
            env!("CARGO_MANIFEST_DIR")
        );
        std::fs::read(&path).unwrap_or_else(|e| panic!("{path}: {e}; run scripts/bootstrap.sh"))
    }

    fn int(v: i64) -> ParamValueDto {
        ParamValue::Int(v).into()
    }

    fn sma(instance: &str, period: i64) -> IndicatorInstanceDto {
        IndicatorInstanceDto {
            instance: instance.into(),
            module_id: "builtin.sma".into(),
            params: vec![NamedParamDto {
                name: "period".into(),
                value: int(period),
            }],
            colors: vec![],
            hidden: false,
        }
    }

    #[test]
    fn lists_the_builtins_first_in_their_order() {
        let (_dir, engine) = open_temp();
        let list = engine.indicators();
        assert_eq!(list.error, None);
        assert!(list.failed.is_empty(), "{:?}", list.failed);
        let ids: Vec<&str> = list.indicators.iter().map(|i| i.meta.id.as_str()).collect();
        assert_eq!(
            &ids[..3],
            ["builtin.sma", "builtin.ema", "builtin.bollinger"]
        );
        assert_eq!(ids.len(), 10);
        assert!(list.indicators.iter().all(|i| i.builtin));
    }

    #[test]
    fn sma_meta_converts() {
        let (_dir, engine) = open_temp();
        let list = engine.indicators();
        let sma = &list.indicators[0].meta;
        let period = sma.params.iter().find(|p| p.id == "period").unwrap();
        assert_eq!(period.kind, ParamKindDto::Int);
        assert!(period.min_int.is_some() && period.max_int.is_some());
        assert_eq!(period.default_value.kind, ParamKindDto::Int);
        assert_eq!(sma.series[0].kind, SeriesKindDto::Line);
        assert_eq!(sma.series[0].pane, PaneDto::Price);
        let rsi = &list.indicators[3].meta;
        assert_eq!(rsi.id, "builtin.rsi");
        assert!(rsi.series.iter().any(|s| s.pane == PaneDto::Own));
    }

    #[test]
    fn param_values_round_trip() {
        for v in [
            ParamValue::Int(-3),
            ParamValue::Float(1.5),
            ParamValue::Boolean(true),
            ParamValue::Choice("close".into()),
        ] {
            let dto = ParamValueDto::from(v.clone());
            assert_eq!(ParamValue::try_from(dto).unwrap(), v);
        }
        let empty = ParamValueDto {
            kind: ParamKindDto::Int,
            int_value: None,
            float_value: Some(2.0),
            bool_value: None,
            choice_value: None,
        };
        let err = ParamValue::try_from(empty).unwrap_err();
        assert_eq!(err.kind, BridgeErrorKind::InvalidInput);
    }

    #[test]
    fn param_kinds_carry_their_ranges() {
        let spec = ParamSpecDto::from(ParamSpec {
            id: "k".into(),
            label: "K".into(),
            kind: ParamKind::Float { min: 0.5, max: 4.0 },
            default: ParamValue::Float(2.0),
        });
        assert_eq!(spec.kind, ParamKindDto::Float);
        assert_eq!((spec.min_float, spec.max_float), (Some(0.5), Some(4.0)));
        assert_eq!((spec.min_int, spec.max_int), (None, None));
        let choice = ParamSpecDto::from(ParamSpec {
            id: "src".into(),
            label: "Source".into(),
            kind: ParamKind::Choice(vec!["open".into(), "close".into()]),
            default: ParamValue::Choice("close".into()),
        });
        assert_eq!(choice.kind, ParamKindDto::Choice);
        assert_eq!(choice.choices, ["open", "close"]);
    }

    #[test]
    fn bands_name_their_lines() {
        let s = SeriesSpecDto::from(SeriesSpec {
            id: "fill".into(),
            label: "Fill".into(),
            kind: SeriesKind::Band("upper".into(), "lower".into()),
            pane: Pane::Price,
            color: 3,
        });
        assert_eq!(s.kind, SeriesKindDto::Band);
        assert_eq!(s.band_from.as_deref(), Some("upper"));
        assert_eq!(s.band_to.as_deref(), Some("lower"));
    }

    #[test]
    fn chart_indicators_round_trip_in_order() {
        let (_dir, engine) = open_temp();
        assert!(engine.chart_indicators().unwrap().is_empty());
        let mut a = sma("a", 20);
        a.colors = vec![SeriesColorDto {
            series: "sma".into(),
            color: 4,
        }];
        let mut b = sma("b", 50);
        b.hidden = true;
        engine
            .set_chart_indicators(vec![b.clone(), a.clone()])
            .unwrap();
        let back = engine.chart_indicators().unwrap();
        assert_eq!(back.len(), 2);
        assert_eq!(back[0].instance, "b");
        assert!(back[0].hidden);
        assert_eq!(back[1].instance, "a");
        assert_eq!(back[1].colors, a.colors);
        let period = back[1].params.iter().find(|p| p.name == "period").unwrap();
        assert_eq!(period.value, int(20));
    }

    #[test]
    fn an_instance_without_id_is_refused() {
        let (_dir, engine) = open_temp();
        let err = engine.set_chart_indicators(vec![sma("", 5)]).unwrap_err();
        assert_eq!(err.kind, BridgeErrorKind::InvalidInput);
    }

    #[test]
    fn garbage_is_not_an_indicator() {
        let (_dir, engine) = open_temp();
        let err = engine.inspect_indicator(b"not wasm".to_vec()).unwrap_err();
        assert_eq!(err.kind, BridgeErrorKind::InvalidInput);
        let err = engine.install_indicator(b"not wasm".to_vec()).unwrap_err();
        assert_eq!(err.kind, BridgeErrorKind::InvalidInput);
    }

    #[test]
    fn oversized_files_are_refused_before_the_engine() {
        let (_dir, engine) = open_temp();
        let big = vec![0u8; MAX_MODULE_BYTES as usize + 1];
        let err = engine.inspect_indicator(big).unwrap_err();
        assert_eq!(err.kind, BridgeErrorKind::InvalidInput);
        assert!(err.message.contains("limit"), "{}", err.message);
    }

    #[test]
    fn installs_inspects_and_removes_a_custom_indicator() {
        let (_dir, engine) = open_temp();
        let bytes = testguest("ok_echo");
        let inspection = engine.inspect_indicator(bytes.clone()).unwrap();
        assert_eq!(inspection.replaces, None);
        let info = engine.install_indicator(bytes.clone()).unwrap();
        assert!(!info.builtin);
        assert_eq!(info.meta.id, inspection.meta.id);
        let list = engine.indicators();
        assert!(list.indicators.iter().any(|i| i.meta.id == info.meta.id));
        let again = engine.inspect_indicator(bytes).unwrap();
        assert_eq!(again.replaces, Some(info.meta.version.clone()));
        engine.remove_indicator(info.meta.id.clone()).unwrap();
        assert!(
            !engine
                .indicators()
                .indicators
                .iter()
                .any(|i| i.meta.id == info.meta.id)
        );
    }

    #[test]
    fn repainting_modules_are_flagged() {
        let (_dir, engine) = open_temp();
        let info = engine.install_indicator(testguest("repaints")).unwrap();
        assert!(info.repaints);
    }

    #[test]
    fn builtins_cannot_be_removed() {
        let (_dir, engine) = open_temp();
        let err = engine.remove_indicator("builtin.sma".into()).unwrap_err();
        assert_eq!(err.kind, BridgeErrorKind::InvalidInput);
    }

    #[test]
    fn computes_an_sma_by_hand() {
        // Closes 1..=6; SMA(3) = NaN, NaN, 2, 3, 4, 5 (in price units, not ticks).
        let (_dir, engine) = open_seeded(&[1, 2, 3, 4, 5, 6]);
        engine.set_chart_indicators(vec![sma("s", 3)]).unwrap();
        let out = engine
            .compute_indicators("binance".into(), "TESTUSDT".into(), "1h".into(), T0)
            .unwrap();
        assert_eq!(out.len(), 1);
        let r = &out[0];
        assert_eq!(r.error, None);
        assert_eq!((r.first_time, r.last_time), (T0, T0 + 5 * HOUR));
        let v = &r.series[0].values;
        assert_eq!(v.len(), 6);
        assert!(v[0].is_nan() && v[1].is_nan());
        for (got, want) in v[2..].iter().zip([2.0, 3.0, 4.0, 5.0]) {
            assert!((got - want).abs() < 1e-9, "{got} != {want}");
        }
    }

    #[test]
    fn compute_cuts_to_from_time_and_skips_hidden() {
        let (_dir, engine) = open_seeded(&[1, 2, 3, 4, 5, 6]);
        let mut hidden = sma("h", 2);
        hidden.hidden = true;
        engine
            .set_chart_indicators(vec![sma("s", 3), hidden])
            .unwrap();
        let out = engine
            .compute_indicators(
                "binance".into(),
                "TESTUSDT".into(),
                "1h".into(),
                T0 + 4 * HOUR,
            )
            .unwrap();
        assert_eq!(out.len(), 1);
        assert_eq!(out[0].first_time, T0 + 4 * HOUR);
        let v = &out[0].series[0].values;
        assert_eq!(v.len(), 2);
        assert!((v[0] - 4.0).abs() < 1e-9 && (v[1] - 5.0).abs() < 1e-9);
    }

    #[test]
    fn a_failing_instance_carries_only_its_error() {
        // The engine refuses to install a module that fails on sample bars, so a failure at
        // compute time (fuel, memory, a bar the samples lacked) is converted directly.
        let r = IndicatorResultDto::from(InstanceResult {
            instance: "bad".into(),
            result: Err("out of fuel".into()),
        });
        assert_eq!(r.instance, "bad");
        assert_eq!(r.error.as_deref(), Some("out of fuel"));
        assert!(r.series.is_empty());
        assert_eq!((r.first_time, r.last_time), (0, 0));
    }

    #[test]
    fn a_module_that_fails_on_sample_bars_is_not_installed() {
        let (_dir, engine) = open_temp();
        let err = engine
            .install_indicator(testguest("returns_err"))
            .unwrap_err();
        assert_eq!(err.kind, BridgeErrorKind::InvalidInput);
        assert!(err.message.contains("bad period"), "{}", err.message);
    }

    #[test]
    fn compute_refuses_a_bad_timeframe_and_unknown_pair() {
        let (_dir, engine) = open_temp();
        let err = engine
            .compute_indicators("binance".into(), "X".into(), "7x".into(), 0)
            .unwrap_err();
        assert_eq!(err.kind, BridgeErrorKind::InvalidInput);
        let err = engine
            .compute_indicators("binance".into(), "NOPEUSDT".into(), "1h".into(), 0)
            .unwrap_err();
        assert_eq!(err.kind, BridgeErrorKind::InvalidInput);
    }

    #[test]
    fn markers_convert() {
        let s = SeriesOutDto::from(SeriesOut {
            id: "m".into(),
            data: SeriesData::Markers(vec![Marker {
                index: 2,
                shape: MarkerShape::Down,
                text: Some("S".into()),
            }]),
        });
        assert!(s.values.is_empty());
        assert_eq!(
            s.markers,
            vec![MarkerDto {
                index: 2,
                shape: MarkerShapeDto::Down,
                text: Some("S".into()),
            }]
        );
    }
}
