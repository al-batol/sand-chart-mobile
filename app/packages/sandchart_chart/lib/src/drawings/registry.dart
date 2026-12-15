import 'package:sandchart_chart/src/drawings/model.dart';
import 'package:sandchart_chart/src/drawings/tool_def.dart';
import 'package:sandchart_chart/src/drawings/tools/annotations.dart';
import 'package:sandchart_chart/src/drawings/tools/channel.dart';
import 'package:sandchart_chart/src/drawings/tools/lines.dart';
import 'package:sandchart_chart/src/drawings/tools/position.dart';
import 'package:sandchart_chart/src/drawings/tools/zones.dart';

/// Every tool in palette order, group by group.
const List<DrawingTool> drawingTools = [
  TrendTool(),
  RayTool(),
  ExtendedTool(),
  HlineTool(),
  HrayTool(),
  VlineTool(),
  ChannelTool(),
  FibTool(),
  RectTool(),
  PositionTool(PositionSide.long),
  PositionTool(PositionSide.short),
  TextTool(),
  ArrowTool(),
  NoteTool(),
  BrushTool(),
];

final Map<String, DrawingTool> _byKind = () {
  final m = <String, DrawingTool>{};
  for (final t in drawingTools) {
    // The first tool of a kind paints it: long and short paint any position.
    m.putIfAbsent(t.kind, () => t);
  }
  return m;
}();

final Map<ToolId, DrawingTool> _byId = {for (final t in drawingTools) t.id: t};

/// The tool that paints and edits [body].
DrawingTool toolFor(DrawingBody body) => _byKind[body.kind]!;

/// The palette tool with this id.
DrawingTool toolById(ToolId id) => _byId[id]!;

/// The tools of a group in palette order.
List<DrawingTool> toolsOf(ToolGroup group) => [
  for (final t in drawingTools)
    if (t.group == group) t,
];

/// The palette tool a stored drawing reads as: a trend with one extend flag
/// is a ray, a short position the short tool.
ToolId toolIdOf(DrawingBody body) => switch (body) {
  TrendBody(:final extendLeft, :final extendRight)
      when extendLeft && extendRight =>
    ToolId.extended,
  TrendBody(:final extendLeft, :final extendRight)
      when extendLeft || extendRight =>
    ToolId.ray,
  PositionBody(side: PositionSide.short) => ToolId.short,
  _ => toolFor(body).id,
};
