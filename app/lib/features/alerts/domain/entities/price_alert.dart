import 'package:equatable/equatable.dart';

import 'package:sandchart_mobile/features/chart/domain/entities/instrument.dart';

/// Which way the price must move through the level for an alert to fire.
enum AlertDirection {
  /// From below the level to it or above it.
  above,

  /// From above the level to it or below it.
  below,

  /// Either way.
  cross,
}

/// What an alert watches.
sealed class AlertTarget extends Equatable {
  const AlertTarget();
}

/// A fixed price, in ticks at the alert's `priceScale`.
final class PriceTarget extends AlertTarget {
  const PriceTarget(this.price);

  final int price;

  @override
  List<Object?> get props => [price];
}

/// A line drawing (`hline`, `hray`, `trend` or `channel`) of the same pair;
/// the level follows the line.
final class LineTarget extends AlertTarget {
  const LineTarget(this.drawingId);

  final String drawingId;

  @override
  List<Object?> get props => [drawingId];
}

/// An alert as the engine stores it. Prices are ticks at [priceScale], the
/// instrument's current tick size.
final class PriceAlert extends Equatable {
  const PriceAlert({
    required this.id,
    required this.instrument,
    required this.priceScale,
    required this.target,
    required this.direction,
    required this.active,
    required this.createdAt,
    this.triggeredAt,
    this.triggeredPrice,
  });

  final String id;
  final InstrumentId instrument;
  final int priceScale;
  final AlertTarget target;
  final AlertDirection direction;

  /// False once it fired; re-arming sets it again.
  final bool active;
  final DateTime createdAt;
  final DateTime? triggeredAt;

  /// Ticks at [priceScale].
  final int? triggeredPrice;

  /// The price to show the chart at: where it fired, else the alert's price.
  /// `null` for a line alert that has not fired.
  int? get level =>
      triggeredPrice ??
      switch (target) {
        PriceTarget(:final price) => price,
        LineTarget() => null,
      };

  @override
  List<Object?> get props => [
    id,
    instrument,
    priceScale,
    target,
    direction,
    active,
    createdAt,
    triggeredAt,
    triggeredPrice,
  ];
}

/// What the app sends to create an alert. [priceScale] may be any scale (for
/// example the decimals the user typed): the engine rescales the price to the
/// instrument's tick size.
final class NewAlert extends Equatable {
  const NewAlert({
    required this.instrument,
    required this.priceScale,
    required this.target,
    required this.direction,
  });

  final InstrumentId instrument;
  final int priceScale;
  final AlertTarget target;
  final AlertDirection direction;

  @override
  List<Object?> get props => [instrument, priceScale, target, direction];
}
