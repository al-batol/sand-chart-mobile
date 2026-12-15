import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sandchart_mobile/core/layout/adaptive_scaffold.dart';
import 'package:sandchart_mobile/core/router/routes.dart';
import 'package:sandchart_mobile/features/alerts/presentation/cubit/alerts_cubit.dart';
import 'package:sandchart_mobile/features/alerts/presentation/pages/alerts_page.dart';
import 'package:sandchart_mobile/features/alerts/presentation/widgets/create_alert_sheet.dart';
import 'package:sandchart_mobile/features/chart/presentation/pages/chart_page.dart';
import 'package:sandchart_mobile/features/market/presentation/pages/search_page.dart';
import 'package:sandchart_mobile/features/market/presentation/pages/watchlist_page.dart';
import 'package:sandchart_mobile/features/replay/presentation/pages/replay_page.dart';
import 'package:sandchart_mobile/features/settings/presentation/pages/about_page.dart';
import 'package:sandchart_mobile/features/settings/presentation/pages/modules_page.dart';
import 'package:sandchart_mobile/features/settings/presentation/pages/settings_page.dart';
import 'package:sandchart_mobile/l10n/l10n.dart';

final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>(
  debugLabel: 'root',
);

/// Built per frame so the labels follow the app's language.
List<AdaptiveDestination> _destinations(BuildContext context) {
  final l10n = context.l10n;
  return [
    AdaptiveDestination(
      icon: Icons.candlestick_chart_outlined,
      selectedIcon: Icons.candlestick_chart,
      label: l10n.navChart,
    ),
    AdaptiveDestination(
      icon: Icons.list_alt_outlined,
      selectedIcon: Icons.list_alt,
      label: l10n.navWatchlist,
    ),
    AdaptiveDestination(
      icon: Icons.notifications_none,
      selectedIcon: Icons.notifications,
      label: l10n.navAlerts,
    ),
    AdaptiveDestination(
      icon: Icons.settings_outlined,
      selectedIcon: Icons.settings,
      label: l10n.navSettings,
    ),
  ];
}

/// The one router. Four tabs in a [StatefulShellRoute.indexedStack] so each
/// tab keeps its state; full-screen pages (search, later replay) sit on the
/// root navigator above the tabs.
GoRouter createRouter({String? initialLocation}) => GoRouter(
  navigatorKey: rootNavigatorKey,
  initialLocation: initialLocation ?? AppRoutes.root,
  routes: [
    GoRoute(
      path: AppRoutes.root,
      // M3: go to the last opened chart (engine setting) instead.
      redirect: (_, _) =>
          AppRoutes.chart(AppRoutes.defaultSymbol, AppRoutes.defaultTimeframe),
    ),
    StatefulShellRoute.indexedStack(
      builder: (context, state, shell) => AdaptiveScaffold(
        destinations: _destinations(context),
        selectedIndex: shell.currentIndex,
        onDestinationSelected: (i) =>
            shell.goBranch(i, initialLocation: i == shell.currentIndex),
        body: shell,
      ),
      branches: [
        StatefulShellBranch(
          // A branch's default location cannot be a parameterised path.
          initialLocation: AppRoutes.chart(
            AppRoutes.defaultSymbol,
            AppRoutes.defaultTimeframe,
          ),
          routes: [
            GoRoute(
              path: AppRoutes.chartPattern,
              builder: (context, state) => ChartPage(
                symbol: state.pathParameters['symbol']!,
                timeframe: state.pathParameters['tf']!,
                source: state.uri.queryParameters['source'],
                level: state.uri.queryParameters['level'],
                onSetAlert: (context, id, price) => CreateAlertSheet.show(
                  context,
                  onSubmit: context.read<AlertsCubit>().create,
                  instrument: id,
                  price: price,
                ).ignore(),
              ),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.watchlist,
              builder: (_, _) => const WatchlistPage(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.alerts,
              builder: (_, _) => const AlertsPage(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.settings,
              builder: (_, _) => const SettingsPage(),
              routes: [
                GoRoute(
                  path: 'modules',
                  builder: (_, _) => const ModulesPage(),
                ),
                GoRoute(path: 'about', builder: (_, _) => const AboutPage()),
              ],
            ),
          ],
        ),
      ],
    ),
    GoRoute(
      path: AppRoutes.search,
      parentNavigatorKey: rootNavigatorKey,
      pageBuilder: (_, _) =>
          const MaterialPage(fullscreenDialog: true, child: SearchPage()),
    ),
    GoRoute(
      path: AppRoutes.replayPattern,
      parentNavigatorKey: rootNavigatorKey,
      builder: (_, state) => ReplayPage(
        symbol: state.pathParameters['symbol']!,
        timeframe: state.pathParameters['tf']!,
        source: state.uri.queryParameters['source'],
      ),
    ),
  ],
);
