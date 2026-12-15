import 'package:sandchart_bridge/sandchart_bridge.dart';

import 'package:sandchart_mobile/features/chart/domain/entities/instrument.dart';
import 'package:sandchart_mobile/features/drawings/domain/entities/drawing.dart';
import 'package:sandchart_mobile/features/drawings/domain/entities/position_result.dart';

/// Converts between bridge DTOs and drawing entities. Ticks stay `int`.
abstract final class DrawingMapper {
  static Drawing fromDto(DrawingDto d) => Drawing(
    id: d.id,
    instrument: InstrumentId(source: d.source, symbol: d.symbol),
    priceScale: d.priceScale,
    bodyJson: d.bodyJson,
    color: d.color,
    width: d.width,
    dash: d.dash,
    locked: d.locked,
    hidden: d.hidden,
    z: d.z,
    updatedAt: d.updatedAt,
  );

  static DrawingDto toDto(Drawing d) => DrawingDto(
    id: d.id,
    source: d.instrument.source,
    symbol: d.instrument.symbol,
    priceScale: d.priceScale,
    bodyJson: d.bodyJson,
    color: d.color,
    width: d.width,
    dash: d.dash,
    locked: d.locked,
    hidden: d.hidden,
    z: d.z,
    updatedAt: d.updatedAt,
  );

  static PositionDto positionToDto(PositionQuery q) => PositionDto(
    drawingId: q.drawingId,
    side: q.long ? PositionSideDto.long : PositionSideDto.short,
    entryTime: q.entryTime,
    entryPrice: q.entryPrice,
    stop: q.stop,
    take: q.take,
    endTime: q.endTime,
  );

  static PositionResult outcomeFromDto(PositionOutcomeDto o) => PositionResult(
    drawingId: o.drawingId,
    status: switch (o.status) {
      PositionStatusDto.open => PositionResultStatus.open,
      PositionStatusDto.take => PositionResultStatus.take,
      PositionStatusDto.stop => PositionResultStatus.stop,
    },
    exitTime: o.exitTime,
    ambiguous: o.ambiguous,
    r: o.r,
  );
}
