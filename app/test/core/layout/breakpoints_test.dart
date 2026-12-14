import 'package:flutter_test/flutter_test.dart';

import 'package:sandchart_mobile/core/layout/breakpoints.dart';

void main() {
  test('window size classes follow Material 3 breakpoints', () {
    expect(WindowSize.fromWidth(0), WindowSize.compact);
    expect(WindowSize.fromWidth(599.9), WindowSize.compact);
    expect(WindowSize.fromWidth(600), WindowSize.medium);
    expect(WindowSize.fromWidth(839.9), WindowSize.medium);
    expect(WindowSize.fromWidth(840), WindowSize.expanded);
    expect(WindowSize.fromWidth(1366), WindowSize.expanded);
  });
}
