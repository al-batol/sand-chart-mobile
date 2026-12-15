import 'package:flutter_test/flutter_test.dart';
import 'package:sandchart_chart/sandchart_chart.dart';

import 'package:sandchart_mobile/features/drawings/domain/entities/drawing.dart';
import 'package:sandchart_mobile/features/drawings/domain/entities/position_result.dart';
import 'package:sandchart_mobile/features/drawings/presentation/mappers/drawing_view_mapper.dart';

import '../fixtures.dart';

void main() {
  test('a stored drawing reaches the chart and comes back the same', () {
    final d = hline('d1', p: 777, z: 4, color: 3);
    final chart = DrawingViewMapper.toChart(d)!;
    expect(chart.body, const HlineBody(777));
    expect(chart.style.color, 3);
    expect(
      DrawingViewMapper.fromChart(chart, instrument: btc, priceScale: 2),
      d,
    );
  });

  test('a kind this version cannot draw is left out', () {
    const unknown = Drawing(
      id: 'x',
      instrument: btc,
      priceScale: 2,
      bodyJson: '{"kind":"pitchfork"}',
    );
    const broken = Drawing(
      id: 'y',
      instrument: btc,
      priceScale: 2,
      bodyJson: 'not json',
    );
    expect(DrawingViewMapper.toChartList([unknown, broken, hline('a')]), [
      DrawingViewMapper.toChart(hline('a')),
    ]);
  });

  test('only positions are asked for outcomes', () {
    expect(DrawingViewMapper.positionQuery(hline('a')), isNull);
    final q = DrawingViewMapper.positionQuery(long('p', t: 5, entry: 100))!;
    expect(q.long, isTrue);
    expect(q.entryTime, 5);
    expect(q.stop, 0);
    expect(q.take, 300);
  });

  test('outcome statuses map one to one', () {
    for (final s in PositionResultStatus.values) {
      final o = DrawingViewMapper.outcome(
        PositionResult(drawingId: 'p', status: s, r: 0),
      );
      expect(o.status.name, s.name);
    }
  });
}
