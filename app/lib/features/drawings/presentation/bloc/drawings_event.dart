part of 'drawings_bloc.dart';

sealed class DrawingsEvent {
  const DrawingsEvent();
}

/// The chart shows [id] on [timeframe]; new drawings are made at
/// [priceScale].
final class DrawingsOpened extends DrawingsEvent {
  const DrawingsOpened(this.id, this.timeframe, this.priceScale);

  final InstrumentId id;
  final Timeframe timeframe;
  final int priceScale;
}

/// Edits, applied and saved one after another.
sealed class DrawingsEditEvent extends DrawingsEvent {
  const DrawingsEditEvent();
}

/// The user placed, moved, styled or deleted drawings: one undo step.
final class DrawingsStepCommitted extends DrawingsEditEvent {
  const DrawingsStepCommitted(this.step);

  final DrawingStep step;
}

final class DrawingsUndone extends DrawingsEditEvent {
  const DrawingsUndone();
}

final class DrawingsRedone extends DrawingsEditEvent {
  const DrawingsRedone();
}

/// Work out position outcomes again (positions changed, bars loaded or a new
/// bar closed).
final class DrawingsOutcomesRequested extends DrawingsEvent {
  const DrawingsOutcomesRequested();
}
