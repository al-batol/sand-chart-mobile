/// Every path in one place. Build paths with these helpers, never with string
/// literals in features, so a renamed route fails to compile.
abstract final class AppRoutes {
  static const String root = '/';
  static const String chartPattern = '/chart/:symbol/:tf';
  static const String watchlist = '/watchlist';
  static const String alerts = '/alerts';
  static const String settings = '/settings';
  static const String settingsModules = '/settings/modules';
  static const String settingsAbout = '/settings/about';
  static const String search = '/search';

  static const String defaultSymbol = 'BTCUSDT';
  static const String defaultTimeframe = '1h';

  static String chart(String symbol, String timeframe) =>
      '/chart/${Uri.encodeComponent(symbol)}/${Uri.encodeComponent(timeframe)}';
}
