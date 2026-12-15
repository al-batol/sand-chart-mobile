import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sandchart_mobile/core/layout/responsive_builder.dart';
import 'package:sandchart_mobile/core/router/routes.dart';
import 'package:sandchart_mobile/l10n/l10n.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(context.l10n.settingsTitle)),
    body: MaxWidthBox(
      child: ListView(
        children: [
          ListTile(
            leading: const Icon(Icons.extension_outlined),
            title: Text(context.l10n.settingsModules),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.go(AppRoutes.settingsModules),
          ),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: Text(context.l10n.settingsAbout),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.go(AppRoutes.settingsAbout),
          ),
        ],
      ),
    ),
  );
}
