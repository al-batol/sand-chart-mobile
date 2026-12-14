import 'package:material_ui/material_ui.dart';

import 'package:sandchart_mobile/core/widgets/status_views.dart';

class WatchlistPage extends StatelessWidget {
  const WatchlistPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Watchlist')),
    body: const ComingSoonView(title: 'Watchlist', milestone: 'M3'),
  );
}
