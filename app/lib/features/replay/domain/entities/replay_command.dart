import 'package:equatable/equatable.dart';

import 'package:sandchart_mobile/features/replay/domain/entities/replay_trading.dart';

/// A trade action at the bar on screen. The engine checks it (funds, the
/// position, the cut) and refuses one that breaks a rule.
sealed class ReplayCommand extends Equatable {
  const ReplayCommand();
}

/// A new order. [price] for a limit only; [stop] (required while flat) and
/// [take] become the position's when the order opens it.
final class PlaceOrder extends ReplayCommand {
  const PlaceOrder({
    required this.side,
    required this.type,
    required this.qty,
    this.price,
    this.stop,
    this.take,
  });

  final OrderSide side;
  final OrderType type;
  final int qty;
  final int? price;
  final int? stop;
  final int? take;

  @override
  List<Object?> get props => [side, type, qty, price, stop, take];
}

final class CancelOrder extends ReplayCommand {
  const CancelOrder(this.id);

  final int id;

  @override
  List<Object?> get props => [id];
}

/// A new price and/or quantity for a pending limit.
final class ModifyOrder extends ReplayCommand {
  const ModifyOrder(this.id, {this.price, this.qty});

  final int id;
  final int? price;
  final int? qty;

  @override
  List<Object?> get props => [id, price, qty];
}

/// New stop and/or take for the position; [removeTake] drops the take.
final class ProtectPosition extends ReplayCommand {
  const ProtectPosition({this.stop, this.take, this.removeTake = false});

  final int? stop;
  final int? take;
  final bool removeTake;

  @override
  List<Object?> get props => [stop, take, removeTake];
}

/// Closes the whole position at the close of the bar on screen.
final class ClosePosition extends ReplayCommand {
  const ClosePosition();

  @override
  List<Object?> get props => const [];
}
