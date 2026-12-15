import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sandchart_chart/sandchart_chart.dart';

/// Upstream's shared validation fixture: the bodies the engine accepts.
List<Map<String, Object?>> fixtureBodies() {
  final file = File(
    '../../../third_party/sandchart/crates/core/tests/fixtures/drawings_valid.json',
  );
  final json = jsonDecode(file.readAsStringSync()) as Map<String, Object?>;
  return [
    for (final c in json['cases']! as List)
      ((c as Map<String, Object?>)['drawing']! as Map<String, Object?>)['body']!
          as Map<String, Object?>,
  ];
}

void main() {
  test(
    'every body of the engine fixture parses and writes back the same JSON',
    () {
      final bodies = fixtureBodies();
      final kinds = <String>{};
      for (final json in bodies) {
        final body = DrawingBody.fromJson(json);
        expect(body, isNotNull, reason: '$json');
        // Through a string, as the bridge carries it.
        final again = jsonDecode(jsonEncode(body!.toJson()));
        expect(again, json, reason: '$json');
        kinds.add(body.kind);
      }
      expect(kinds, hasLength(12));
    },
  );

  test('a kind from a newer version is null, a broken known kind throws', () {
    expect(DrawingBody.fromJson({'kind': 'spiral'}), isNull);
    expect(() => DrawingBody.fromJson({'kind': 'hline'}), throwsA(anything));
  });

  test('ticks at the safe-integer edge stay exact', () {
    const max = maxTicks;
    final body = DrawingBody.fromJson(
      jsonDecode('{"kind":"hline","p":-$max}') as Map<String, Object?>,
    )!;
    expect((body as HlineBody).p, -9007199254740991);
    expect(jsonEncode(body.toJson()), '{"kind":"hline","p":-9007199254740991}');
  });

  test('a trend line writes log only when set, as the engine does', () {
    const a = Anchor(1, 100);
    const b = Anchor(2, 200);
    expect(const TrendBody(a: a, b: b).toJson().containsKey('log'), isFalse);
    expect(const TrendBody(a: a, b: b, log: true).toJson()['log'], isTrue);
  });

  test('bodies compare by value, lists included', () {
    const a = Anchor(1, 100);
    const b = Anchor(2, 200);
    expect(
      const FibBody(a: a, b: b, levels: [0, 0.5]),
      const FibBody(a: a, b: b, levels: [0, 0.5]),
    );
    expect(
      const FibBody(a: a, b: b, levels: [0, 0.5]),
      isNot(const FibBody(a: a, b: b, levels: [0, 0.618])),
    );
    expect(const BrushBody([a, b]), const BrushBody([a, b]));
    expect(const HlineBody(5), isNot(const VlineBody(5)));
  });

  test('position rules follow the engine', () {
    const long = PositionBody(
      side: PositionSide.long,
      entry: Anchor(1000, 100),
      stop: 90,
      take: 120,
      endT: 2000,
    );
    expect(long.isValid, isTrue);
    expect(long.copyWith(stop: 100).isValid, isFalse);
    expect(long.copyWith(endT: 1000).isValid, isFalse);
    const short = PositionBody(
      side: PositionSide.short,
      entry: Anchor(1000, 100),
      stop: 110,
      take: 85,
      endT: 2000,
    );
    expect(short.isValid, isTrue);
    expect(short.copyWith(take: 101).isValid, isFalse);
  });
}
