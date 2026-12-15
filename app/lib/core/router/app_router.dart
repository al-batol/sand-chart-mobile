import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sandchart_mobile/core/layout/adaptive_scaffold.dart';
import 'package:sandchart_mobile/core/router/routes.dart';
import 'package:sandchart_mobile/features/alerts/presentation/pages/alerts_page.dart';
import 'package:sandchart_mobile/features/chart/presentation/pages/chart_page.dart';
import 'package:sandchart_mobile/features/market/presentation/pages/search_page.dart';
import 'package:sandchart_mobile/features/market/presentation/pages/watchlist_page.dart';
import 'package:sandchart_mobile/features/settings/presentation/pages/about_page.dart';
import 'package:sandchart_mobile/features/settings/presentation/pages/modules_page.dart';
import 'package:sandchart_mobile/features/settings/presentation/pages/settings_page.dart';

final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>(
  debugLabel: 'root',
);

const _destinations = [
  AdaptiveDestination(
    icon: Icons.candlestick_chart_outlined,
    selectedIcon: Icons.candlestick_chart,
    label: 'Chart',
  ),
  AdaptiveDestination(
    icon: Icons.list_alt_outlined,
    selectedIcon: Icons.list_alt,
    label: 'Watchlist',
  ),
  AdaptiveDestination(
    icon: Icons.notifications_none,
    selectedIcon: Icons.notifications,
    label: 'Alerts',
  ),
  AdaptiveDestination(
    icon: Icons.settings_outlined,
    selectedIcon: Icons.settings,
    label: 'Settings',
  ),
];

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
        destinations: _destinations,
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
  ],
);
