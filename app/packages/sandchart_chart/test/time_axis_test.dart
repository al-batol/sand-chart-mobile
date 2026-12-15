import 'package:flutter_test/flutter_test.dart';
import 'package:sandchart_chart/src/engine/time_axis.dart';

void main() {
  const minute = 60000;
  const hour = 60 * minute;
  const day = 24 * hour;
  // 2026-11-27 14:05 UTC, a Friday.
  final t = DateTime.utc(2026, 11, 27, 14, 5).millisecondsSinceEpoch;

  group('formatTimeLabel', () {
    test('intraday shows the clock', () {
      expect(formatTimeLabel(t, 5 * minute, t - 5 * minute), '14:05');
    });

    test('a new day shows weekday, day and month', () {
      final midnight = DateTime.utc(2026, 11, 28).millisecondsSinceEpoch;
      expect(formatTimeLabel(midnight, hour, midnight - hour), 'Sat 28 Nov');
    });

    test('a new year shows the year', () {
      final ny = DateTime.utc(2027).millisecondsSinceEpoch;
      expect(formatTimeLabel(ny, day, ny - day), '2027');
    });

    test('daily bars show the day, the month when it changes', () {
      expect(formatTimeLabel(t, day, t - day), '27');
      final dec = DateTime.utc(2026, 12).millisecondsSinceEpoch;
      expect(formatTimeLabel(dec, day, dec - day), 'Dec');
    });
  });

  test('formatCrosshairTime', () {
    expect(formatCrosshairTime(t, hour), 'Fri 27 Nov 2026 14:05');
    expect(formatCrosshairTime(t, day), '27 Nov 2026');
  });

  test('barStepMs takes the smallest recent gap', () {
    // A missing bar (gap of 2 h) must not double the 1 h step.
    expect(barStepMs([0, 3600000, 10800000, 14400000], 4), hour);
    expect(barStepMs([0], 1), hour);
  });

  test('timeMarks picks round hours about 100 px apart', () {
    // 1 h bars from midnight, 10 px wide: 100 px = 10 h -> 12 h interval.
    final time = [for (var i = 0; i < 48; i++) (i * hour).toDouble()];
    final marks = timeMarks(time, 48, 0, 47, 10, 1000, (i) => i * 10.0);
    expect(marks, [12, 24, 36]);
  });
}
