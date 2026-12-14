import 'package:material_ui/material_ui.dart';

import 'package:sandchart_mobile/core/widgets/status_views.dart';

/// Full-screen pair search. Pops with the chosen symbol (M3).
class SearchPage extends StatelessWidget {
  const SearchPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Search')),
    body: const ComingSoonView(title: 'Pair search', milestone: 'M3'),
  );
}
