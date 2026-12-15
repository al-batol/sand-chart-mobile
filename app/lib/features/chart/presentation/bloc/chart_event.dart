part of 'chart_bloc.dart';

sealed class ChartEvent {
  const ChartEvent();
}

/// Events that (re)start the chart session: each one cancels the previous
/// load and live stream (restartable).
sealed class ChartSessionEvent extends ChartEvent {
  const ChartSessionEvent();
}

/// Open [id] on [timeframe]: load the newest page, then follow live candles.
final class ChartOpened extends ChartSessionEvent {
  const ChartOpened(this.id, this.timeframe);

  final InstrumentId id;
  final Timeframe timeframe;
}

/// Load the open chart again after a failure.
final class ChartRetried extends ChartSessionEvent {
  const ChartRetried();
}

/// The app went to the background: stop the live stream.
final class ChartPaused extends ChartSessionEvent {
  const ChartPaused();
}

/// The app came back: fill the gap from the engine, then follow live again.
final class ChartResumed extends ChartSessionEvent {
  const ChartResumed();
}

/// The user scrolled near the oldest loaded candle.
final class ChartOlderRequested extends ChartEvent {
  const ChartOlderRequested();
}
