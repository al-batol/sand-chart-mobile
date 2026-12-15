import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sandchart_mobile/core/di/injection.dart';
import 'package:sandchart_mobile/core/layout/responsive_builder.dart';
import 'package:sandchart_mobile/core/widgets/status_views.dart';
import 'package:sandchart_mobile/features/settings/presentation/cubit/about_cubit.dart';
import 'package:sandchart_mobile/l10n/l10n.dart';

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => getIt<AboutCubit>()..load().ignore(),
    child: const AboutView(),
  );
}

/// Split from [AboutPage] so widget tests can pump it with a mocked cubit.
class AboutView extends StatelessWidget {
  const AboutView({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(context.l10n.settingsAbout)),
    body: BlocBuilder<AboutCubit, AboutState>(
      builder: (context, state) => switch (state) {
        AboutInitial() || AboutLoading() => const LoadingView(),
        AboutFailure(:final message) => ErrorView(
          message: message,
          onRetry: () => context.read<AboutCubit>().load(),
        ),
        AboutReady(:final info) => MaxWidthBox(
          child: ListView(
            children: [
              ListTile(title: Text(context.l10n.aboutAppName)),
              ListTile(
                title: Text(context.l10n.aboutBridge),
                subtitle: Text(info.bridgeVersion),
              ),
              ListTile(
                title: Text(context.l10n.aboutCore),
                subtitle: Text(info.shortCoreRevision),
              ),
              ListTile(
                title: Text(context.l10n.aboutLicence),
                subtitle: const Text('MIT OR Apache-2.0'),
              ),
            ],
          ),
        ),
      },
    ),
  );
}
