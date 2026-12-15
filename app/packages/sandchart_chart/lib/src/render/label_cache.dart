import 'dart:collection';

import 'package:flutter/painting.dart';

/// Laid-out axis labels, reused across frames so panning does not lay out
/// the same text again. Bounded; the oldest entries go first.
class LabelCache {
  LabelCache({this.capacity = 256});

  final int capacity;
  final LinkedHashMap<(String, TextStyle, double), TextPainter> _map =
      LinkedHashMap();

  TextPainter get(String text, TextStyle style, TextScaler scaler) {
    final key = (text, style, scaler.scale(1));
    final hit = _map.remove(key);
    if (hit != null) {
      _map[key] = hit;
      return hit;
    }
    final tp = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
      textScaler: scaler,
      maxLines: 1,
    )..layout();
    _map[key] = tp;
    if (_map.length > capacity) {
      _map.remove(_map.keys.first)!.dispose();
    }
    return tp;
  }

  void clear() {
    for (final tp in _map.values) {
      tp.dispose();
    }
    _map.clear();
  }
}
