import 'package:material_ui/material_ui.dart';

import 'package:sandchart_mobile/core/widgets/status_views.dart';

class ModulesPage extends StatelessWidget {
  const ModulesPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Modules and hosts')),
    body: const ComingSoonView(title: 'Modules', milestone: 'M8'),
  );
}
