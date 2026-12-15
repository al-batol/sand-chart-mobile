//! The replay feature's bridge calls (M7): one replay session at a time, stepped bar by
//! bar over cached candles, with simulated orders and their results, saved to and opened
//! from desktop-compatible `.replay` files. The engine owns the session and every number;
//! Dart only shows what [`ReplayStateDto`] says.
//!
//! Trade commands carry the cut the user saw (`ReplayStateDto::cut`); the engine refuses
//! one given at another cut, so a command never acts on bars the user has not seen.

use sandchart_core::orders::{
    Account, CancelReason, Cancelled, ExitReason, OrderSide, OrderType, PendingOrder, PositionView,
    Trade,
};
use sandchart_core::position::Side;
use sandchart_core::replay::{Command, Stats};
use sandchart_core::{InstrumentId, Timeframe};
use sandchart_engine::{EngineError, ReplayState, StepOutcome, Stopped};

use crate::api::dto::{BridgeError, BridgeErrorKind, CandleDto, InstrumentDto};
use crate::api::engine::SandchartEngine;
use crate::runtime::runtime;

/// Most pages of candles [`SandchartEngine::replay_start_near`] reads back to reach its
/// time: 50 pages of 1,000 bars, about 5.7 years of hours.
const MAX_PAGES_BACK: usize = 50;

/// Largest `.replay` file the engine reads (`sandchart_core::replay::MAX_FILE_BYTES`).
pub const REPLAY_MAX_FILE_BYTES: u32 = 32 * 1024 * 1024;

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum TradeSide {
    Long,
    Short,
}

impl From<Side> for TradeSide {
    fn from(s: Side) -> Self {
        match s {
            Side::Long => Self::Long,
            Side::Short => Self::Short,
        }
    }
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum ReplayOrderSide {
    Buy,
    Sell,
}

impl From<OrderSide> for ReplayOrderSide {
    fn from(s: OrderSide) -> Self {
        match s {
            OrderSide::Buy => Self::Buy,
            OrderSide::Sell => Self::Sell,
        }
    }
}

impl From<ReplayOrderSide> for OrderSide {
    fn from(s: ReplayOrderSide) -> Self {
        match s {
            ReplayOrderSide::Buy => Self::Buy,
            ReplayOrderSide::Sell => Self::Sell,
        }
    }
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum ReplayOrderType {
    Market,
    Limit,
}

impl From<ReplayOrderType> for OrderType {
    fn from(t: ReplayOrderType) -> Self {
        match t {
            ReplayOrderType::Market => Self::Market,
            ReplayOrderType::Limit => Self::Limit,
        }
    }
}

/// Why a trade ended, or that it has not.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum TradeExit {
    Take,
    Stop,
    Manual,
    /// Still open at the cut.
    Open,
    /// Still open when the replay caught up with real time; it does not count.
    Unfinished,
}

impl From<ExitReason> for TradeExit {
    fn from(r: ExitReason) -> Self {
        match r {
            ExitReason::Take => Self::Take,
            ExitReason::Stop => Self::Stop,
            ExitReason::Manual => Self::Manual,
            ExitReason::Open => Self::Open,
            ExitReason::Unfinished => Self::Unfinished,
        }
    }
}

/// One trade, flat to flat. Prices in price ticks, money in quote price ticks.
#[derive(Debug, Clone, PartialEq)]
pub struct TradeDto {
    pub side: TradeSide,
    /// Open time of the candle of the first fill.
    pub entry_time: i64,
    pub entry_price: i64,
    pub initial_stop: i64,
    pub stop: i64,
    pub take: Option<i64>,
    /// Open time of the candle of the last reducing fill; `None` while open.
    pub exit_time: Option<i64>,
    pub exit_price: Option<i64>,
    pub exit: TradeExit,
    /// The stop candle also touched the take or a reducing limit.
    pub ambiguous: bool,
    /// Largest quantity held, in quantity ticks.
    pub qty: i64,
    /// 1R in quote price ticks.
    pub risk: i64,
    /// Net of fees; while open, marked to the close at the cut.
    pub pnl: i64,
    pub fees: i64,
    pub r: f64,
}

impl From<Trade> for TradeDto {
    fn from(t: Trade) -> Self {
        Self {
            side: t.side.into(),
            entry_time: t.entry_time,
            entry_price: t.entry_price,
            initial_stop: t.initial_stop,
            stop: t.stop,
            take: t.take,
            exit_time: t.exit_time,
            exit_price: t.exit_price,
            exit: t.reason.into(),
            ambiguous: t.ambiguous,
            qty: t.qty,
            risk: t.risk,
            pnl: t.pnl,
            fees: t.fees,
            r: t.r,
        }
    }
}

/// Statistics over the closed trades, computed by the engine.
#[derive(Debug, Clone, Copy, PartialEq)]
pub struct ReplayStatsDto {
    pub count: u32,
    pub wins: u32,
    pub losses: u32,
    pub win_rate: f64,
    pub total_r: f64,
    pub average_r: f64,
    /// `None` without losses.
    pub profit_factor: Option<f64>,
    pub max_drawdown_r: f64,
    pub longest_losing_streak: u32,
    pub net_pnl: i64,
    pub fees: i64,
    pub return_pct: f64,
    pub balance: i64,
    pub max_drawdown: i64,
    pub max_drawdown_pct: f64,
}

impl From<Stats> for ReplayStatsDto {
    fn from(s: Stats) -> Self {
        Self {
            count: s.count,
            wins: s.wins,
            losses: s.losses,
            win_rate: s.win_rate,
            total_r: s.total_r,
            average_r: s.average_r,
            profit_factor: s.profit_factor,
            max_drawdown_r: s.max_drawdown_r,
            longest_losing_streak: s.longest_losing_streak,
            net_pnl: s.net_pnl,
            fees: s.fees,
            return_pct: s.return_pct,
            balance: s.balance,
            max_drawdown: s.max_drawdown,
            max_drawdown_pct: s.max_drawdown_pct,
        }
    }
}

/// The open position at the cut.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub struct ReplayPositionDto {
    pub side: TradeSide,
    pub qty: i64,
    pub avg_entry: i64,
    pub stop: i64,
    pub take: Option<i64>,
    pub risk: i64,
    /// Marked to the close at the cut, before fees.
    pub unrealized: i64,
}

impl From<PositionView> for ReplayPositionDto {
    fn from(p: PositionView) -> Self {
        Self {
            side: p.side.into(),
            qty: p.qty,
            avg_entry: p.avg_entry,
            stop: p.stop,
            take: p.take,
            risk: p.risk,
            unrealized: p.unrealized,
        }
    }
}

/// A limit order waiting to fill.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub struct ReplayOrderDto {
    pub id: u32,
    pub side: ReplayOrderSide,
    pub qty: i64,
    pub price: i64,
    pub stop: Option<i64>,
    pub take: Option<i64>,
    pub placed: i64,
}

impl From<PendingOrder> for ReplayOrderDto {
    fn from(o: PendingOrder) -> Self {
        Self {
            id: o.id,
            side: o.side.into(),
            qty: o.qty,
            price: o.price,
            stop: o.stop,
            take: o.take,
            placed: o.placed,
        }
    }
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum ReplayCancelReason {
    /// The position went flat.
    PositionClosed,
    /// The stop reached the price of a limit that adds to the position.
    BelowStop,
}

/// An order the session cancelled by itself.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub struct ReplayCancelledDto {
    pub id: u32,
    pub time: i64,
    pub reason: ReplayCancelReason,
}

impl From<Cancelled> for ReplayCancelledDto {
    fn from(c: Cancelled) -> Self {
        Self {
            id: c.id,
            time: c.time,
            reason: match c.reason {
                CancelReason::PositionClosed => ReplayCancelReason::PositionClosed,
                CancelReason::BelowStop => ReplayCancelReason::BelowStop,
            },
        }
    }
}

/// The session as a chart of `timeframe` shows it. See `sandchart_engine::ReplayState`.
#[derive(Debug, Clone, PartialEq)]
pub struct ReplayStateDto {
    pub instrument: InstrumentDto,
    /// The step resolution, a timeframe code.
    pub base: String,
    /// The timeframe of `bars`.
    pub timeframe: String,
    /// Index of the bar that holds the first replayed base candle.
    pub start: u32,
    /// Index of the last revealed bar.
    pub current: u32,
    /// Close time of the last revealed base candle; trade commands carry it.
    pub cut: i64,
    pub at_end: bool,
    pub caught_up: bool,
    pub caught_up_at: Option<i64>,
    /// The last bar is still forming (a timeframe above the base).
    pub partial: bool,
    pub newer_error: Option<String>,
    /// Index of `bars[0]`.
    pub from: u32,
    pub bars: Vec<CandleDto>,
    /// Index of `trades[0]` among all trades.
    pub trades_from: u32,
    pub trades: Vec<TradeDto>,
    pub stats: ReplayStatsDto,
    /// Balance in quote price ticks.
    pub balance: i64,
    /// Fee of every fill in parts per million.
    pub fee_ppm: u32,
    /// The balance and fee are fixed: an order was given.
    pub account_locked: bool,
    pub position: Option<ReplayPositionDto>,
    pub orders: Vec<ReplayOrderDto>,
    pub cancelled: Vec<ReplayCancelledDto>,
    /// Free funds for an order that opens or adds, in quote price ticks.
    pub free: i64,
}

impl From<ReplayState> for ReplayStateDto {
    fn from(s: ReplayState) -> Self {
        Self {
            instrument: s.instrument.into(),
            base: s.base.code().to_owned(),
            timeframe: s.tf.code().to_owned(),
            start: s.start,
            current: s.current,
            cut: s.cut,
            at_end: s.at_end,
            caught_up: s.caught_up,
            caught_up_at: s.caught_up_at,
            partial: s.partial,
            newer_error: s.newer_error,
            from: s.from,
            bars: s.bars.into_iter().map(Into::into).collect(),
            trades_from: s.trades_from,
            trades: s.trades.into_iter().map(Into::into).collect(),
            stats: s.stats.into(),
            balance: s.account.balance,
            fee_ppm: s.account.fee_ppm,
            account_locked: s.account_locked,
            position: s.position.map(Into::into),
            orders: s.orders.into_iter().map(Into::into).collect(),
            cancelled: s.cancelled.into_iter().map(Into::into).collect(),
            free: s.free,
        }
    }
}

/// Why a [`SandchartEngine::replay_step_until_exit`] stopped.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum ReplayStopped {
    /// The open trade exited on the last revealed bar.
    TradeClosed,
    /// `max_bars` bars were revealed.
    MaxBars,
    /// The replay caught up with real time: its backtest is finished.
    CaughtUp,
    /// No bar is left now (the state's `newer_error` may say why).
    AtEnd,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub struct ReplayStepDto {
    /// The cut after the step.
    pub cut: i64,
    /// Base bars revealed.
    pub bars: u32,
    pub stopped: ReplayStopped,
}

impl From<StepOutcome> for ReplayStepDto {
    fn from(o: StepOutcome) -> Self {
        Self {
            cut: o.cut,
            bars: o.bars,
            stopped: match o.stopped {
                Stopped::TradeClosed => ReplayStopped::TradeClosed,
                Stopped::CaughtUp => ReplayStopped::CaughtUp,
                Stopped::AtEnd => ReplayStopped::AtEnd,
                // No condition is asked for, so no bar is a candidate.
                Stopped::MaxBars | Stopped::Candidate => ReplayStopped::MaxBars,
            },
        }
    }
}

fn parse_timeframe(code: &str) -> Result<Timeframe, BridgeError> {
    Timeframe::from_code(code)
        .ok_or_else(|| BridgeError::invalid(format!("unknown timeframe {code:?}")))
}

/// A replay refusal is the user's input breaking a rule (a cut, funds, a file), so Dart
/// shows the engine's message; anything else keeps its kind.
fn replay_error(e: EngineError) -> BridgeError {
    match e {
        EngineError::Replay(message) => BridgeError {
            kind: BridgeErrorKind::InvalidInput,
            message,
        },
        other => other.into(),
    }
}

/// The open time of the bar a replay of `candles` starting near `time` begins at: the first
/// one opening at or after `time`, never the newest one (it may still be forming, and a
/// replay needs a bar to step to). `None` without two candles.
fn start_bar(candles: &[i64], time: i64) -> Option<i64> {
    if candles.len() < 2 {
        return None;
    }
    let i = candles.partition_point(|&t| t < time);
    Some(candles[i.min(candles.len() - 2)])
}

impl SandchartEngine {
    /// Starts a replay of `source/symbol` stepping `base`, at the cached bar that opens at
    /// `start_time` (one the chart showed), with up to 500 bars of context before it.
    /// Replaces any open replay.
    pub fn replay_start(
        &self,
        source: String,
        symbol: String,
        base: String,
        start_time: i64,
    ) -> Result<ReplayStateDto, BridgeError> {
        let tf = parse_timeframe(&base)?;
        let id = InstrumentId { source, symbol };
        let st = runtime()
            .block_on(self.core().replay_start(&id, tf, start_time))
            .map_err(replay_error)?;
        Ok(st.into())
    }

    /// Starts a replay at the first bar that opens at or after `time` (ms), loading older
    /// pages of `base` until they reach it (at most 50 pages); a time before the pair's
    /// history starts at its first bar. For a start picked by date or at random.
    pub fn replay_start_near(
        &self,
        source: String,
        symbol: String,
        base: String,
        time: i64,
    ) -> Result<ReplayStateDto, BridgeError> {
        let tf = parse_timeframe(&base)?;
        let id = InstrumentId { source, symbol };
        let engine = self.core();
        let start = runtime().block_on(async {
            let mut times: Vec<i64> = Vec::new();
            let mut before = None;
            for _ in 0..MAX_PAGES_BACK {
                let page = engine.load_chart(&id, tf, before).await?;
                let older: Vec<i64> = page
                    .candles
                    .iter()
                    .map(|c| c.open_time)
                    .filter(|&t| times.first().is_none_or(|&f| t < f))
                    .collect();
                let done = page.at_history_start
                    || older.is_empty()
                    || older.first().is_some_and(|&f| f <= time);
                times.splice(0..0, older);
                if done {
                    break;
                }
                before = times.first().copied();
            }
            Ok::<_, EngineError>(start_bar(&times, time))
        })?;
        let start = start.ok_or_else(|| {
            BridgeError::invalid(format!("not enough {} bars to replay", tf.code()))
        })?;
        let st = runtime()
            .block_on(engine.replay_start(&id, tf, start))
            .map_err(replay_error)?;
        Ok(st.into())
    }

    /// Reveals up to `n` more base bars; returns the cut. Refused once caught up.
    pub fn replay_step(&self, n: u32) -> Result<i64, BridgeError> {
        runtime()
            .block_on(self.core().replay_step(n))
            .map_err(replay_error)
    }

    /// Reveals bars until the open trade exits (or, flat, until an order fills and that
    /// trade exits), at most `max_bars` (1 to 5,000), or until no bar is left.
    pub fn replay_step_until_exit(&self, max_bars: u32) -> Result<ReplayStepDto, BridgeError> {
        let out = runtime()
            .block_on(self.core().replay_step_until(None, max_bars))
            .map_err(replay_error)?;
        Ok(out.into())
    }

    /// The session as a chart of `timeframe` (the base or one built from it) shows it: bars
    /// from index `cursor` on, trades from index `trades_from` on, and everything else whole.
    pub fn replay_state(
        &self,
        timeframe: String,
        cursor: u32,
        trades_from: u32,
    ) -> Result<ReplayStateDto, BridgeError> {
        let tf = parse_timeframe(&timeframe)?;
        let st = self
            .core()
            .replay_state(tf, cursor, trades_from)
            .map_err(replay_error)?;
        Ok(st.into())
    }

    /// A new order at the cut `cut`. A market order fills at the close of the cut's bar; a
    /// limit at `price` from the next bar. `stop` (required while flat) and `take` become the
    /// position's when the order opens it. The engine numbers it and checks the funds.
    #[allow(clippy::too_many_arguments)] // one flat call per order, as the ticket gives it
    pub fn replay_order(
        &self,
        cut: i64,
        side: ReplayOrderSide,
        order_type: ReplayOrderType,
        qty: i64,
        price: Option<i64>,
        stop: Option<i64>,
        take: Option<i64>,
    ) -> Result<(), BridgeError> {
        self.command(Command::Order {
            time: cut,
            id: 0,
            side: side.into(),
            kind: order_type.into(),
            qty,
            price,
            stop,
            take,
        })
    }

    /// Cancels pending order `id`.
    pub fn replay_cancel(&self, cut: i64, id: u32) -> Result<(), BridgeError> {
        self.command(Command::Cancel { time: cut, id })
    }

    /// A new price and/or quantity for pending limit `id`.
    pub fn replay_modify(
        &self,
        cut: i64,
        id: u32,
        price: Option<i64>,
        qty: Option<i64>,
    ) -> Result<(), BridgeError> {
        self.command(Command::Modify {
            time: cut,
            id,
            price,
            qty,
        })
    }

    /// A new stop and/or take for the position; `no_take` removes the take.
    pub fn replay_protect(
        &self,
        cut: i64,
        stop: Option<i64>,
        take: Option<i64>,
        no_take: bool,
    ) -> Result<(), BridgeError> {
        self.command(Command::Protect {
            time: cut,
            stop,
            take,
            no_take,
        })
    }

    /// Closes the whole position at the close of the cut's bar.
    pub fn replay_close(&self, cut: i64) -> Result<(), BridgeError> {
        self.command(Command::Close { time: cut })
    }

    /// The session's balance (quote price ticks) and fee (ppm); refused after the first order.
    pub fn replay_set_account(&self, balance: i64, fee_ppm: u32) -> Result<(), BridgeError> {
        self.core()
            .replay_set_account(Account { balance, fee_ppm })
            .map_err(replay_error)
    }

    /// The default name of the session's file, `<symbol>-<base>.replay`.
    pub fn replay_file_name(&self) -> Result<String, BridgeError> {
        self.core().replay_file_name().map_err(replay_error)
    }

    /// The session as a `.replay` file (JSON, as desktop Sandchart writes it): no candle
    /// after the cut.
    pub fn replay_export(&self) -> Result<Vec<u8>, BridgeError> {
        self.core().replay_export().map_err(replay_error)
    }

    /// Opens a `.replay` file (from desktop or this app) as the session, at its cut, with
    /// its trades. A file the engine refuses leaves the open session as it was.
    pub fn replay_open(&self, bytes: Vec<u8>) -> Result<ReplayStateDto, BridgeError> {
        if bytes.len() > REPLAY_MAX_FILE_BYTES as usize {
            return Err(BridgeError::invalid(format!(
                "the replay file is {} bytes, above the {REPLAY_MAX_FILE_BYTES} byte limit",
                bytes.len()
            )));
        }
        let st = self.core().replay_open(&bytes).map_err(replay_error)?;
        Ok(st.into())
    }

    /// Closes the session; the pair's live updates flow again.
    pub fn replay_exit(&self) {
        self.core().replay_exit();
    }

    fn command(&self, cmd: Command) -> Result<(), BridgeError> {
        self.core().replay_command(cmd).map_err(replay_error)
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use sandchart_core::replay::ReplayFile;
    use sandchart_core::{Candle, Instrument};
    use serde_json::Value;

    const H: i64 = 3_600_000;
    const T0: i64 = 1_700_000_000_000 - 1_700_000_000_000 % H;

    fn open_temp() -> (tempfile::TempDir, SandchartEngine) {
        let dir = tempfile::tempdir().unwrap();
        let engine = SandchartEngine::open(dir.path().display().to_string(), None).unwrap();
        (dir, engine)
    }

    fn bar(i: i64, [open, high, low, close]: [i64; 4]) -> Candle {
        Candle {
            open_time: T0 + i * H,
            open,
            high,
            low,
            close,
            volume: 3,
        }
    }

    /// Five 1h bars, revealed through the second; balance 10 000.00, no fee, whole units.
    fn file() -> Vec<u8> {
        ReplayFile {
            instrument: Instrument {
                id: InstrumentId {
                    source: "binance".into(),
                    symbol: "BTCUSDT".into(),
                },
                base: "BTC".into(),
                quote: "USDT".into(),
                price_scale: 2,
                qty_scale: 0,
            },
            base: Timeframe::H1,
            candles: vec![
                bar(0, [100, 105, 95, 100]),
                bar(1, [100, 105, 95, 100]),
                bar(2, [100, 104, 96, 102]),
                bar(3, [102, 112, 101, 110]),
                bar(4, [110, 125, 108, 121]),
            ],
            start: T0 + 2 * H,
            cut: T0 + 2 * H,
            commands: Vec::new(),
            caught_up_at: None,
            marks: Vec::new(),
            account: Account {
                balance: 1_000_000,
                fee_ppm: 0,
            },
        }
        .to_json()
        .into_bytes()
    }

    /// A long of 10 at the close of bar 1 (100), stop 90, take 120.
    fn buy_ten(engine: &SandchartEngine, cut: i64) {
        engine
            .replay_order(
                cut,
                ReplayOrderSide::Buy,
                ReplayOrderType::Market,
                10,
                None,
                Some(90),
                Some(120),
            )
            .unwrap();
    }

    #[test]
    fn an_opened_file_shows_its_bars_up_to_the_cut() {
        let (_dir, engine) = open_temp();
        let st = engine.replay_open(file()).unwrap();
        assert_eq!(st.instrument.symbol, "BTCUSDT");
        assert_eq!((st.base.as_str(), st.timeframe.as_str()), ("1h", "1h"));
        assert_eq!(st.cut, T0 + 2 * H);
        assert_eq!(st.bars.len(), 2);
        assert_eq!((st.start, st.current, st.from), (1, 1, 0));
        assert!(!st.at_end && !st.caught_up && !st.account_locked);
        assert_eq!((st.balance, st.fee_ppm, st.free), (1_000_000, 0, 1_000_000));
        assert!(st.trades.is_empty() && st.position.is_none());
        assert_eq!(engine.replay_file_name().unwrap(), "BTCUSDT-1h.replay");
    }

    #[test]
    fn a_trade_steps_to_its_take_with_hand_computed_results() {
        let (_dir, engine) = open_temp();
        let cut = engine.replay_open(file()).unwrap().cut;
        buy_ten(&engine, cut);

        let st = engine.replay_state("1h".into(), 2, 0).unwrap();
        assert!(st.bars.is_empty(), "the cursor skips bars Dart has");
        assert!(st.account_locked);
        let p = st.position.unwrap();
        assert_eq!(
            (p.side, p.qty, p.avg_entry, p.stop, p.take),
            (TradeSide::Long, 10, 100, 90, Some(120))
        );
        assert_eq!(st.free, 1_000_000 - 1_000);

        assert_eq!(engine.replay_step(1).unwrap(), T0 + 3 * H);
        let st = engine.replay_state("1h".into(), 2, 0).unwrap();
        assert_eq!(st.bars.len(), 1);
        assert_eq!(st.bars[0].close, 102);
        assert_eq!(st.position.unwrap().unrealized, 20); // (102 - 100) × 10
        assert_eq!(st.trades.len(), 1);
        assert_eq!(st.trades[0].exit, TradeExit::Open);

        engine.replay_step(2).unwrap();
        let st = engine.replay_state("1h".into(), 0, 0).unwrap();
        assert!(st.at_end);
        assert!(st.position.is_none());
        let t = &st.trades[0];
        assert_eq!(t.exit, TradeExit::Take);
        assert_eq!((t.entry_time, t.entry_price), (T0 + H, 100));
        assert_eq!((t.exit_time, t.exit_price), (Some(T0 + 4 * H), Some(120)));
        assert_eq!((t.qty, t.risk, t.pnl, t.fees), (10, 100, 200, 0));
        assert!((t.r - 2.0).abs() < 1e-12);
        let s = st.stats;
        assert_eq!((s.count, s.wins, s.losses), (1, 1, 0));
        assert_eq!((s.net_pnl, s.balance), (200, 1_000_200));
        assert!((s.total_r - 2.0).abs() < 1e-12);
        assert!((s.return_pct - 0.02).abs() < 1e-9);
    }

    #[test]
    fn stepping_until_the_exit_stops_on_the_take_bar() {
        let (_dir, engine) = open_temp();
        let cut = engine.replay_open(file()).unwrap().cut;
        buy_ten(&engine, cut);
        let out = engine.replay_step_until_exit(100).unwrap();
        assert_eq!(out.stopped, ReplayStopped::TradeClosed);
        assert_eq!((out.bars, out.cut), (3, T0 + 5 * H));
        let err = engine.replay_step_until_exit(0).unwrap_err();
        assert_eq!(err.kind, BridgeErrorKind::InvalidInput);
    }

    #[test]
    fn commands_at_another_cut_or_beyond_the_funds_are_refused() {
        let (_dir, engine) = open_temp();
        let cut = engine.replay_open(file()).unwrap().cut;
        let stale = engine
            .replay_order(
                cut - H,
                ReplayOrderSide::Buy,
                ReplayOrderType::Market,
                1,
                None,
                Some(90),
                None,
            )
            .unwrap_err();
        assert_eq!(stale.kind, BridgeErrorKind::InvalidInput);
        // 10 001 × 100 is above the 1 000 000 ticks free.
        let funds = engine
            .replay_order(
                cut,
                ReplayOrderSide::Buy,
                ReplayOrderType::Market,
                10_001,
                None,
                Some(90),
                None,
            )
            .unwrap_err();
        assert!(
            funds.message.contains("not enough funds"),
            "{}",
            funds.message
        );
        assert!(
            engine
                .replay_state("1h".into(), 0, 0)
                .unwrap()
                .trades
                .is_empty()
        );
    }

    #[test]
    fn limits_are_modified_and_cancelled_and_positions_protected_and_closed() {
        let (_dir, engine) = open_temp();
        let cut = engine.replay_open(file()).unwrap().cut;
        engine.replay_set_account(500_000, 1_000).unwrap();
        engine
            .replay_order(
                cut,
                ReplayOrderSide::Buy,
                ReplayOrderType::Limit,
                5,
                Some(90),
                Some(80),
                None,
            )
            .unwrap();
        let st = engine.replay_state("1h".into(), 0, 0).unwrap();
        assert_eq!(st.orders.len(), 1);
        let id = st.orders[0].id;
        assert_eq!((st.orders[0].price, st.orders[0].qty), (90, 5));
        engine.replay_modify(cut, id, Some(91), Some(6)).unwrap();
        let o = engine.replay_state("1h".into(), 0, 0).unwrap().orders[0];
        assert_eq!((o.price, o.qty), (91, 6));
        engine.replay_cancel(cut, id).unwrap();
        assert!(
            engine
                .replay_state("1h".into(), 0, 0)
                .unwrap()
                .orders
                .is_empty()
        );
        // The account is fixed once an order was given.
        assert!(engine.replay_set_account(1, 0).is_err());

        buy_ten(&engine, cut);
        engine.replay_protect(cut, Some(95), None, true).unwrap();
        let p = engine
            .replay_state("1h".into(), 0, 0)
            .unwrap()
            .position
            .unwrap();
        assert_eq!((p.stop, p.take), (95, None));
        let cut = engine.replay_step(1).unwrap();
        engine.replay_close(cut).unwrap();
        let st = engine.replay_state("1h".into(), 0, 0).unwrap();
        assert!(st.position.is_none());
        let t = &st.trades[0];
        assert_eq!((t.exit, t.exit_price), (TradeExit::Manual, Some(102)));
    }

    #[test]
    fn an_exported_session_opens_again_with_the_same_results() {
        let (_dir, engine) = open_temp();
        let cut = engine.replay_open(file()).unwrap().cut;
        buy_ten(&engine, cut);
        engine.replay_step(1).unwrap();
        let before = engine.replay_state("1h".into(), 0, 0).unwrap();
        let bytes = engine.replay_export().unwrap();
        engine.replay_exit();
        assert!(engine.replay_state("1h".into(), 0, 0).is_err());

        let (_dir2, other) = open_temp();
        let after = other.replay_open(bytes).unwrap();
        assert_eq!(after.cut, before.cut);
        assert_eq!(after.trades, before.trades);
        assert_eq!(after.stats, before.stats);
        assert_eq!(after.position, before.position);
        // Nothing after the cut is written.
        assert!(after.at_end);
    }

    #[test]
    fn a_refused_file_leaves_the_session_as_it_was() {
        let (_dir, engine) = open_temp();
        let cut = engine.replay_open(file()).unwrap().cut;
        let err = engine.replay_open(b"{}".to_vec()).unwrap_err();
        assert_eq!(err.kind, BridgeErrorKind::InvalidInput);
        assert_eq!(engine.replay_state("1h".into(), 0, 0).unwrap().cut, cut);
        let big = engine
            .replay_open(vec![b' '; REPLAY_MAX_FILE_BYTES as usize + 1])
            .unwrap_err();
        assert!(big.message.contains("limit"));
    }

    #[test]
    fn a_higher_timeframe_shows_the_forming_bar() {
        let (_dir, engine) = open_temp();
        engine.replay_open(file()).unwrap();
        let st = engine.replay_state("4h".into(), 0, 0).unwrap();
        assert_eq!(st.timeframe, "4h");
        let err = engine.replay_state("7x".into(), 0, 0).unwrap_err();
        assert_eq!(err.kind, BridgeErrorKind::InvalidInput);
    }

    #[test]
    fn a_start_needs_a_cached_bar() {
        let (_dir, engine) = open_temp();
        let err = engine
            .replay_start("binance".into(), "NOPEUSDT".into(), "1h".into(), T0)
            .unwrap_err();
        assert_eq!(err.kind, BridgeErrorKind::InvalidInput);
        assert!(engine.replay_step(1).is_err(), "no replay is open");
    }

    #[test]
    fn the_start_bar_is_the_first_at_or_after_the_time_but_never_the_newest() {
        let times = [10, 20, 30, 40];
        assert_eq!(start_bar(&times, 0), Some(10));
        assert_eq!(start_bar(&times, 20), Some(20));
        assert_eq!(start_bar(&times, 21), Some(30));
        assert_eq!(start_bar(&times, 99), Some(30));
        assert_eq!(start_bar(&[10], 0), None);
    }

    /// Every `.replay` file of the core's hand-written fixture (the one desktop Sandchart's
    /// own tests use) opens through the bridge with the fixture's trades and statistics, and
    /// every file the fixture refuses is refused.
    #[test]
    fn desktop_fixture_files_give_the_same_results() {
        let fixture: Value = serde_json::from_str(include_str!(
            "../../../../third_party/sandchart/crates/core/tests/fixtures/replay.json"
        ))
        .unwrap();
        let mut opened = 0;
        for case in fixture["files"].as_array().unwrap() {
            let name = case["name"].as_str().unwrap();
            let bytes = serde_json::to_vec(&case["file"]).unwrap();
            let (_dir, engine) = open_temp();
            let got = engine.replay_open(bytes);
            let Some(want) = case.get("expect").filter(|e| !e.is_null()) else {
                assert!(got.is_err(), "{name}: should be refused");
                continue;
            };
            let st = got.unwrap_or_else(|e| panic!("{name}: {e}"));
            opened += 1;
            let trades = want["trades"].as_array().unwrap();
            assert_eq!(st.trades.len(), trades.len(), "{name}");
            for (t, w) in st.trades.iter().zip(trades) {
                assert_eq!(t.entry_time, w["entryTime"].as_i64().unwrap(), "{name}");
                assert_eq!(t.entry_price, w["entryPrice"].as_i64().unwrap(), "{name}");
                assert_eq!(t.stop, w["stop"].as_i64().unwrap(), "{name}");
                assert_eq!(t.take, w["take"].as_i64(), "{name}");
                assert_eq!(t.exit_time, w["exitTime"].as_i64(), "{name}");
                assert_eq!(t.exit_price, w["exitPrice"].as_i64(), "{name}");
                let reason = format!("{:?}", t.exit).to_lowercase();
                assert_eq!(reason, w["reason"].as_str().unwrap(), "{name}");
                assert!((t.r - w["r"].as_f64().unwrap()).abs() < 1e-9, "{name}");
            }
            let s = &want["stats"];
            assert_eq!(
                st.stats.count,
                s["count"].as_u64().unwrap() as u32,
                "{name}"
            );
            assert_eq!(st.stats.wins, s["wins"].as_u64().unwrap() as u32, "{name}");
            assert_eq!(
                st.stats.losses,
                s["losses"].as_u64().unwrap() as u32,
                "{name}"
            );
            assert!(
                (st.stats.total_r - s["totalR"].as_f64().unwrap()).abs() < 1e-9,
                "{name}"
            );
        }
        assert!(opened >= 5, "the fixture opened {opened} files");
    }
}
