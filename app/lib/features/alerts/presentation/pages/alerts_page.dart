import 'package:material_ui/material_ui.dart';

import 'package:sandchart_mobile/core/widgets/status_views.dart';

class AlertsPage extends StatelessWidget {
  const AlertsPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Alerts')),
    body: const ComingSoonView(title: 'Alerts', milestone: 'M6'),
  );
}
