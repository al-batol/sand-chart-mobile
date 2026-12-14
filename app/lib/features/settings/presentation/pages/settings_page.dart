import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sandchart_mobile/core/layout/responsive_builder.dart';
import 'package:sandchart_mobile/core/router/routes.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Settings')),
    body: MaxWidthBox(
      child: ListView(
        children: [
          ListTile(
            leading: const Icon(Icons.extension_outlined),
            title: const Text('Modules and hosts'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.go(AppRoutes.settingsModules),
          ),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('About'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.go(AppRoutes.settingsAbout),
          ),
        ],
      ),
    ),
  );
}
