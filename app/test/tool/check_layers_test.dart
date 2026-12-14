import 'package:flutter_test/flutter_test.dart';

import '../../tool/check_layers.dart';

void main() {
  List<String> rules(String path, String src) =>
      checkFile(path, src).map((v) => v.rule).toList();

  test('domain importing Flutter is flagged', () {
    expect(
      rules(
        'lib/features/chart/domain/x.dart',
        "import 'package:material_ui/material_ui.dart';",
      ),
      [contains('pure Dart')],
    );
  });

  test('domain importing the bridge or dio is flagged', () {
    expect(
      rules(
        'lib/features/chart/domain/x.dart',
        "import 'package:sandchart_bridge/sandchart_bridge.dart';",
      ),
      hasLength(1),
    );
    expect(
      rules(
        'lib/features/chart/domain/x.dart',
        "import 'package:dio/dio.dart';",
      ),
      hasLength(1),
    );
  });

  test('presentation importing its data layer is flagged', () {
    expect(
      rules(
        'lib/features/chart/presentation/p.dart',
        "import 'package:sandchart_mobile/features/chart/data/repo.dart';",
      ),
      [contains('presentation must not depend on data')],
    );
  });

  test("another feature's domain is allowed, its data is not", () {
    expect(
      rules(
        'lib/features/alerts/domain/a.dart',
        "import 'package:sandchart_mobile/features/chart/domain/entities/candle.dart';",
      ),
      isEmpty,
    );
    expect(
      rules(
        'lib/features/alerts/data/a.dart',
        "import 'package:sandchart_mobile/features/chart/data/x.dart';",
      ),
      hasLength(1),
    );
  });

  test("another feature's public widgets are allowed in presentation", () {
    expect(
      rules(
        'lib/features/chart/presentation/pages/p.dart',
        "import 'package:sandchart_mobile/features/connection/presentation/widgets/w.dart';",
      ),
      isEmpty,
    );
    expect(
      rules(
        'lib/features/chart/presentation/pages/p.dart',
        "import 'package:sandchart_mobile/features/connection/presentation/cubit/c.dart';",
      ),
      hasLength(1),
    );
  });

  test('core must not import features, except router and di', () {
    const imp =
        "import 'package:sandchart_mobile/features/chart/presentation/pages/chart_page.dart';";
    expect(rules('lib/core/network/x.dart', imp), hasLength(1));
    expect(rules('lib/core/router/app_router.dart', imp), isEmpty);
  });

  test('raw colours and literal sizes in features are flagged', () {
    const src = '''
final a = Color(0xFF000000);
final b = Colors.red;
final c = Colors.transparent;
final d = EdgeInsets.all(8);
final e = EdgeInsets.all(Spacing.sm);
final f = TextStyle(fontSize: 12);
final g = BorderRadius.circular(4);
''';
    final r = rules('lib/features/chart/presentation/w.dart', src);
    expect(r, hasLength(5));
  });

  test('relative imports are resolved', () {
    expect(
      rules(
        'lib/features/chart/domain/usecases/u.dart',
        "import '../../data/repo.dart';",
      ),
      [contains('domain must not depend on data')],
    );
  });
}
