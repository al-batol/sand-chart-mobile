part of 'replay_bloc.dart';

sealed class ReplayEvent {
  const ReplayEvent();
}

/// The replay route opened for [id]: show its [timeframe] bars to pick a
/// start from.
final class ReplayOpened extends ReplayEvent {
  const ReplayOpened(this.id, this.timeframe);

  final InstrumentId id;
  final Timeframe timeframe;
}

/// The user scrolled near the oldest bar while picking a start.
final class ReplayOlderStartBarsRequested extends ReplayEvent {
  const ReplayOlderStartBarsRequested();
}

/// Start at the bar that opens at [time], one the picker showed.
final class ReplayStartedAtBar extends ReplayEvent {
  const ReplayStartedAtBar(this.time);

  final int time;
}

/// Start at the first bar opening at or after [time] (a picked date).
final class ReplayStartedNear extends ReplayEvent {
  const ReplayStartedNear(this.time);

  final int time;
}

/// Start at a random bar with room to trade after it.
final class ReplayStartedAtRandom extends ReplayEvent {
  const ReplayStartedAtRandom();
}

/// Open a `.replay` file as the session.
final class ReplayFileOpened extends ReplayEvent {
  const ReplayFileOpened(this.bytes);

  final List<int> bytes;
}

/// Reveal [bars] more base bars.
final class ReplayStepped extends ReplayEvent {
  const ReplayStepped([this.bars = 1]);

  final int bars;
}

/// Reveal bars until the open trade exits.
final class ReplaySkippedToExit extends ReplayEvent {
  const ReplaySkippedToExit();
}

final class ReplayPlayToggled extends ReplayEvent {
  const ReplayPlayToggled();
}

/// Pause playing (the app went to the background, a sheet opened).
final class ReplayPaused extends ReplayEvent {
  const ReplayPaused();
}

final class ReplaySpeedChanged extends ReplayEvent {
  const ReplaySpeedChanged(this.speed);

  final int speed;
}

/// Show the session on [timeframe] (the base or one built from it).
final class ReplayTimeframeChanged extends ReplayEvent {
  const ReplayTimeframeChanged(this.timeframe);

  final Timeframe timeframe;
}

final class ReplayCommandSent extends ReplayEvent {
  const ReplayCommandSent(this.command);

  final ReplayCommand command;
}

final class ReplayAccountChanged extends ReplayEvent {
  const ReplayAccountChanged({required this.balance, required this.feePpm});

  final int balance;
  final int feePpm;
}

/// Share the session as a `.replay` file (save it, send it to desktop).
final class ReplayShareRequested extends ReplayEvent {
  const ReplayShareRequested({this.origin});

  /// Where the share sheet is anchored on tablets: left, top, width, height.
  final (double, double, double, double)? origin;
}

/// Pick a `.replay` file on the device and open it.
final class ReplayOpenFileRequested extends ReplayEvent {
  const ReplayOpenFileRequested();
}

/// End the session and pick a new start.
final class ReplayRestarted extends ReplayEvent {
  const ReplayRestarted();
}

/// The last error or notice was read.
final class ReplayNoticeDismissed extends ReplayEvent {
  const ReplayNoticeDismissed();
}

/// A play tick of play run [run].
final class _ReplayTicked extends ReplayEvent {
  const _ReplayTicked(this.run);

  final int run;
}
