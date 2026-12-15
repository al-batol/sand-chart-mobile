import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sandchart_mobile/core/router/app_router.dart';
import 'package:sandchart_mobile/core/theme/app_theme.dart';
import 'package:sandchart_mobile/features/alerts/presentation/cubit/alerts_cubit.dart';
import 'package:sandchart_mobile/features/alerts/presentation/widgets/alerts_listener.dart';
import 'package:sandchart_mobile/features/connection/presentation/cubit/connection_cubit.dart';
import 'package:sandchart_mobile/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:sandchart_mobile/features/settings/presentation/theme_mapping.dart';
import 'package:sandchart_mobile/l10n/l10n.dart';

/// Text scaling is respected but clamped, so very large accessibility sizes
/// do not break dense chart chrome. Screens must still lay out at 2.0.
const double minTextScale = 0.85;
const double maxTextScale = 2;

class SandchartApp extends StatefulWidget {
  const SandchartApp({
    required this.connectionCubit,
    required this.settingsCubit,
    required this.alertsCubit,
    this.router,
    super.key,
  });

  /// App-wide BLoCs are created by the caller (bootstrap or a test).
  final ConnectionCubit connectionCubit;
  final SettingsCubit settingsCubit;
  final AlertsCubit alertsCubit;
  final GoRouter? router;

  @override
  State<SandchartApp> createState() => _SandchartAppState();
}

class _SandchartAppState extends State<SandchartApp> {
  late final GoRouter _router = widget.router ?? createRouter();

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider.value(value: widget.connectionCubit),
      BlocProvider.value(value: widget.settingsCubit),
      BlocProvider.value(value: widget.alertsCubit),
    ],
    // Theme, candle colours and language follow the engine's settings live.
    child: BlocBuilder<SettingsCubit, SettingsState>(
      buildWhen: (a, b) =>
          a.settings.themeMode != b.settings.themeMode ||
          a.settings.candlePreset != b.settings.candlePreset ||
          a.settings.locale != b.settings.locale,
      builder: (context, state) => MaterialApp.router(
        onGenerateTitle: (context) => context.l10n.appTitle,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(preset: state.settings.candlePreset),
        darkTheme: AppTheme.dark(preset: state.settings.candlePreset),
        themeMode: state.settings.themeMode,
        locale: state.settings.locale,
        routerConfig: _router,
        builder: (context, child) => MediaQuery.withClampedTextScaling(
          minScaleFactor: minTextScale,
          maxScaleFactor: maxTextScale,
          child: AlertsListener(onOpenChart: _router.go, child: child!),
        ),
      ),
    ),
  );
}
