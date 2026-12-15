import 'dart:convert';

import 'package:sandchart_chart/sandchart_chart.dart';

import 'package:sandchart_mobile/features/chart/domain/entities/instrument.dart';
import 'package:sandchart_mobile/features/drawings/domain/entities/drawing.dart';
import 'package:sandchart_mobile/features/drawings/domain/entities/position_result.dart';

/// Converts between the engine's drawings and what the chart paints.
abstract final class DrawingViewMapper {
  /// The body of [d]; null for a kind this version cannot draw (written by a
  /// newer Sandchart) or a malformed one.
  static DrawingBody? bodyOf(Drawing d) {
    try {
      return DrawingBody.fromJson(
        jsonDecode(d.bodyJson) as Map<String, Object?>,
      );
    } on Object {
      return null;
    }
  }

  static ChartDrawing? toChart(Drawing d) {
    final body = bodyOf(d);
    if (body == null) return null;
    return ChartDrawing(
      id: d.id,
      body: body,
      style: DrawingStyle(color: d.color, width: d.width, dash: d.dash),
      locked: d.locked,
      hidden: d.hidden,
      z: d.z,
    );
  }

  static List<ChartDrawing> toChartList(Iterable<Drawing> list) => [
    for (final d in list) ?toChart(d),
  ];

  static Drawing fromChart(
    ChartDrawing d, {
    required InstrumentId instrument,
    required int priceScale,
  }) => Drawing(
    id: d.id,
    instrument: instrument,
    priceScale: priceScale,
    bodyJson: jsonEncode(d.body.toJson()),
    color: d.style.color,
    width: d.style.width,
    dash: d.style.dash,
    locked: d.locked,
    hidden: d.hidden,
    z: d.z,
  );

  static PositionQuery? positionQuery(Drawing d) => switch (bodyOf(d)) {
    PositionBody(
      :final side,
      :final entry,
      :final stop,
      :final take,
      :final endT,
    ) =>
      PositionQuery(
        drawingId: d.id,
        long: side == PositionSide.long,
        entryTime: entry.t,
        entryPrice: entry.p,
        stop: stop,
        take: take,
        endTime: endT,
      ),
    _ => null,
  };

  static PositionOutcome outcome(PositionResult r) => PositionOutcome(
    status: switch (r.status) {
      PositionResultStatus.open => PositionStatus.open,
      PositionResultStatus.take => PositionStatus.take,
      PositionResultStatus.stop => PositionStatus.stop,
    },
    exitTime: r.exitTime,
    ambiguous: r.ambiguous,
    r: r.r,
  );
}
