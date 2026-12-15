import 'package:sandchart_bridge/sandchart_bridge.dart';

import 'package:sandchart_mobile/features/alerts/domain/entities/price_alert.dart';
import 'package:sandchart_mobile/features/chart/domain/entities/instrument.dart';

/// Converts between bridge DTOs and alert entities. Ticks stay `int`.
abstract final class AlertMapper {
  static PriceAlert fromDto(AlertDto dto) => PriceAlert(
    id: dto.id,
    instrument: InstrumentId(source: dto.source, symbol: dto.symbol),
    priceScale: dto.priceScale,
    target: targetFromDto(dto.kind),
    direction: directionFromDto(dto.direction),
    active: dto.active,
    createdAt: _time(dto.createdAt),
    triggeredAt: dto.triggeredAt == null ? null : _time(dto.triggeredAt!),
    triggeredPrice: dto.triggeredPrice,
  );

  static NewAlertDto toDto(NewAlert alert, {required String id}) => NewAlertDto(
    id: id,
    source: alert.instrument.source,
    symbol: alert.instrument.symbol,
    priceScale: alert.priceScale,
    kind: switch (alert.target) {
      PriceTarget(:final price) => AlertKindDto(price: price),
      LineTarget(:final drawingId) => AlertKindDto(drawingId: drawingId),
    },
    direction: directionToDto(alert.direction),
  );

  static AlertTarget targetFromDto(AlertKindDto kind) {
    if (kind.price case final int price) return PriceTarget(price);
    if (kind.drawingId case final String id) return LineTarget(id);
    throw const FormatException('alert without a price or a drawing');
  }

  static AlertDirection directionFromDto(AlertDirectionDto d) => switch (d) {
    AlertDirectionDto.above => AlertDirection.above,
    AlertDirectionDto.below => AlertDirection.below,
    AlertDirectionDto.cross => AlertDirection.cross,
  };

  static AlertDirectionDto directionToDto(AlertDirection d) => switch (d) {
    AlertDirection.above => AlertDirectionDto.above,
    AlertDirection.below => AlertDirectionDto.below,
    AlertDirection.cross => AlertDirectionDto.cross,
  };

  static DateTime _time(int ms) =>
      DateTime.fromMillisecondsSinceEpoch(ms, isUtc: true);
}
