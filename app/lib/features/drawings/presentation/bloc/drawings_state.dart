part of 'drawings_bloc.dart';

enum DrawingsStatus { initial, loading, ready, failure }

@freezed
abstract class DrawingsState with _$DrawingsState {
  const factory DrawingsState({
    @Default(DrawingsStatus.initial) DrawingsStatus status,
    InstrumentId? id,
    @Default(Timeframe.fallback) Timeframe timeframe,

    /// Price decimals new drawings are made at.
    @Default(0) int priceScale,

    /// The view of the engine's drawings, in paint order.
    @Default(<Drawing>[]) List<Drawing> drawings,

    /// Position outcomes on [timeframe], by drawing id.
    @Default(<String, PositionResult>{}) Map<String, PositionResult> outcomes,
    @Default(<DrawingStep>[]) List<DrawingStep> undo,
    @Default(<DrawingStep>[]) List<DrawingStep> redo,

    /// Bumped when [drawings] changed other than by the chart's own edit
    /// (load, undo, redo, a failed save), so the chart takes the list.
    @Default(0) int revision,

    /// A load or save failed; the list is what the engine has.
    Failure? failure,
  }) = _DrawingsState;

  const DrawingsState._();

  bool get canUndo => undo.isNotEmpty;
  bool get canRedo => redo.isNotEmpty;
}
