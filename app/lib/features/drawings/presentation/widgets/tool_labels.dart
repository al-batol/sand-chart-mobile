import 'package:material_ui/material_ui.dart';
import 'package:sandchart_chart/sandchart_chart.dart';

import 'package:sandchart_mobile/l10n/l10n.dart';

/// Names and icons of the drawing tools in the user's language.
extension ToolLabels on BuildContext {
  String toolName(ToolId id) {
    final l = l10n;
    return switch (id) {
      ToolId.trend => l.drawingsToolTrend,
      ToolId.ray => l.drawingsToolRay,
      ToolId.extended => l.drawingsToolExtended,
      ToolId.hline => l.drawingsToolHline,
      ToolId.hray => l.drawingsToolHray,
      ToolId.vline => l.drawingsToolVline,
      ToolId.channel => l.drawingsToolChannel,
      ToolId.fib => l.drawingsToolFib,
      ToolId.rect => l.drawingsToolRect,
      ToolId.long => l.drawingsToolLong,
      ToolId.short => l.drawingsToolShort,
      ToolId.text => l.drawingsToolText,
      ToolId.arrow => l.drawingsToolArrow,
      ToolId.note => l.drawingsToolNote,
      ToolId.brush => l.drawingsToolBrush,
    };
  }

  String toolGroupName(ToolGroup g) {
    final l = l10n;
    return switch (g) {
      ToolGroup.lines => l.drawingsGroupLines,
      ToolGroup.fib => l.drawingsGroupFib,
      ToolGroup.zones => l.drawingsGroupZones,
      ToolGroup.positions => l.drawingsGroupPositions,
      ToolGroup.notes => l.drawingsGroupNotes,
    };
  }
}

IconData toolIcon(ToolId id) => switch (id) {
  ToolId.trend => Icons.show_chart,
  ToolId.ray => Icons.trending_up,
  ToolId.extended => Icons.timeline,
  ToolId.hline => Icons.horizontal_rule,
  ToolId.hray => Icons.east,
  ToolId.vline => Icons.height,
  ToolId.channel => Icons.view_stream_outlined,
  ToolId.fib => Icons.format_list_numbered,
  ToolId.rect => Icons.crop_square,
  ToolId.long => Icons.keyboard_double_arrow_up,
  ToolId.short => Icons.keyboard_double_arrow_down,
  ToolId.text => Icons.text_fields,
  ToolId.arrow => Icons.north_east,
  ToolId.note => Icons.sticky_note_2_outlined,
  ToolId.brush => Icons.brush_outlined,
};
