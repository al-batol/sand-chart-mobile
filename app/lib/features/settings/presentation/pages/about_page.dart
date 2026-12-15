import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sandchart_mobile/core/di/injection.dart';
import 'package:sandchart_mobile/core/layout/responsive_builder.dart';
import 'package:sandchart_mobile/core/widgets/status_views.dart';
import 'package:sandchart_mobile/features/settings/presentation/cubit/about_cubit.dart';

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
    appBar: AppBar(title: const Text('About')),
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
              const ListTile(title: Text('Sandchart mobile')),
              ListTile(
                title: const Text('Bridge'),
                subtitle: Text(info.bridgeVersion),
              ),
              ListTile(
                title: const Text('Sandchart core'),
                subtitle: Text(info.shortCoreRevision),
              ),
              const ListTile(
                title: Text('Licence'),
                subtitle: Text('MIT OR Apache-2.0'),
              ),
            ],
          ),
        ),
      },
    ),
  );
}
