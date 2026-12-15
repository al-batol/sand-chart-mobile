/// Sandchart's chart engine for Flutter.
///
/// A rendering library, not a feature: it takes candles and draws them. It has
/// no use cases, repositories, BLoCs or bridge imports. The app's `chart`
/// feature wires it to the domain. Ported from `app/ui/src/chart` upstream,
/// file by file, keeping names (M3).
library;

export 'src/candle_data.dart';
export 'src/chart_controller.dart'
    show ChartController, ChartCrosshair, ChartFrame, ChartType;
export 'src/chart_style.dart';
export 'src/drawings/coords.dart';
export 'src/drawings/drawing_controller.dart';
export 'src/drawings/drawing_layer.dart';
export 'src/drawings/geometry.dart';
export 'src/drawings/model.dart';
export 'src/drawings/registry.dart';
export 'src/drawings/tool_def.dart';
export 'src/drawings/tools/annotations.dart'
    show
        clampLabelText,
        clampNoteText,
        maxBrushPoints,
        noteBytes,
        noteMaxBytes,
        textMaxChars;
export 'src/drawings/tools/position.dart' show defaultPosition, positionStats;
export 'src/drawings/tools/zones.dart' show fibLevelLabel, fibLevels, fibPrice;
export 'src/engine/price_scale.dart' show PriceScale, PriceScaleMode, autoscale;
export 'src/engine/time_axis.dart' show formatCrosshairTime, formatTimeLabel;
export 'src/engine/viewport.dart';
export 'src/engine/volume.dart' show VolumeMode, formatVolume;
export 'src/format.dart';
export 'src/indicators/indicators.dart';
export 'src/sandchart_chart_widget.dart';
