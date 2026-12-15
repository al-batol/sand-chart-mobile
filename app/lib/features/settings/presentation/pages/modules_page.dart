import 'package:material_ui/material_ui.dart';

import 'package:sandchart_mobile/core/widgets/status_views.dart';
import 'package:sandchart_mobile/l10n/l10n.dart';

class ModulesPage extends StatelessWidget {
  const ModulesPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(context.l10n.settingsModules)),
    body: ComingSoonView(title: context.l10n.settingsModules, milestone: 'M8'),
  );
}
