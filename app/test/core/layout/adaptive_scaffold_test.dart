import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:sandchart_mobile/core/layout/adaptive_scaffold.dart';

import '../../helpers/pump_app.dart';

const _destinations = [
  AdaptiveDestination(
    icon: Icons.show_chart,
    selectedIcon: Icons.show_chart,
    label: 'A',
  ),
  AdaptiveDestination(icon: Icons.list, selectedIcon: Icons.list, label: 'B'),
];

Widget _scaffold() => AdaptiveScaffold(
  destinations: _destinations,
  selectedIndex: 0,
  onDestinationSelected: (_) {},
  body: const SizedBox.expand(),
);

void main() {
  testWidgets('phone portrait uses a bottom navigation bar', (tester) async {
    await tester.pumpThemed(_scaffold());
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byType(NavigationRail), findsNothing);
  });

  testWidgets('phone landscape uses a navigation rail', (tester) async {
    await tester.pumpThemed(_scaffold(), size: const Size(844, 390));
    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
  });

  testWidgets('large tablet extends the rail', (tester) async {
    await tester.pumpThemed(_scaffold(), size: const Size(1366, 1024));
    final rail = tester.widget<NavigationRail>(find.byType(NavigationRail));
    expect(rail.extended, isTrue);
  });
}
