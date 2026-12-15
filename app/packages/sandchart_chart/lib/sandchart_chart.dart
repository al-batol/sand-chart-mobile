/// Sandchart's chart engine for Flutter.
///
/// A rendering library, not a feature: it takes candles and draws them. It has
/// no use cases, repositories, BLoCs or bridge imports. The app's `chart`
/// feature wires it to the domain. Ported from `app/ui/src/chart` upstream,
/// file by file, keeping names (M3).
library;

export 'src/chart_style.dart';
export 'src/format.dart';
