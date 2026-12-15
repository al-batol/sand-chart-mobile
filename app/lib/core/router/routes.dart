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
  static const String replayPattern = '/replay/:symbol/:tf';

  static const String defaultSymbol = 'BTCUSDT';
  static const String defaultTimeframe = '1h';

  /// The chart of `symbol` on `timeframe` (a code such as `1h`).
  ///
  /// `source` is the engine module of the pair; left out it is `binance`.
  /// `level` is a price as a decimal string (for example `42000.5`) the chart
  /// marks, used by alert notifications.
  static String chart(
    String symbol,
    String timeframe, {
    String? source,
    String? level,
  }) {
    final path =
        '/chart/${Uri.encodeComponent(symbol)}/${Uri.encodeComponent(timeframe)}';
    final query = {'source': ?source, 'level': ?level};
    return query.isEmpty
        ? path
        : Uri(path: path, queryParameters: query).toString();
  }

  /// Bar-by-bar replay of `symbol`, starting on `timeframe`.
  static String replay(String symbol, String timeframe, {String? source}) {
    final path =
        '/replay/${Uri.encodeComponent(symbol)}/${Uri.encodeComponent(timeframe)}';
    return source == null
        ? path
        : Uri(path: path, queryParameters: {'source': source}).toString();
  }
}
