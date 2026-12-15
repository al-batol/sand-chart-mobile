import 'dart:math' as math;

const int _minute = 60000;
const int _hour = 60 * _minute;
const int _day = 24 * _hour;
const List<int> _msIntervals = [
  _minute,
  2 * _minute,
  5 * _minute,
  10 * _minute,
  15 * _minute,
  30 * _minute, //
  _hour, 2 * _hour, 3 * _hour, 4 * _hour, 6 * _hour, 12 * _hour,
  _day, 2 * _day, 7 * _day, 14 * _day,
];
const List<int> _monthSteps = [1, 2, 3, 6];
const List<int> _yearSteps = [1, 2, 5, 10, 20, 50, 100];
const double _avgMonth = 30.44 * _day;

const List<String> _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];
const List<String> _weekdays = [
  'Mon',
  'Tue',
  'Wed',
  'Thu',
  'Fri',
  'Sat',
  'Sun',
];

/// Smallest spacing of two time labels in logical pixels.
const double minTimeLabelSpacing = 100;

/// Bar duration of the series: the smallest of the last few gaps, so a
/// missing bar does not double it. One hour with fewer than two bars.
int barStepMs(List<double> time, int count) {
  if (count < 2) return _hour;
  var step = double.infinity;
  for (var i = math.max(1, count - 5); i < count; i++) {
    step = math.min(step, time[i] - time[i - 1]);
  }
  return step.isFinite && step > 0 ? step.toInt() : _hour;
}

String _pad(int n) => n.toString().padLeft(2, '0');

/// Axis label for a bar at [ms] (UTC): coarser units appear when they change
/// from [prevMs]. Bars of a day or longer show dates only. Ported from
/// upstream `format.ts` `formatTimeLabel`.
String formatTimeLabel(int ms, int stepMs, int? prevMs) {
  final d = DateTime.fromMillisecondsSinceEpoch(ms, isUtc: true);
  final prev = prevMs == null
      ? null
      : DateTime.fromMillisecondsSinceEpoch(prevMs, isUtc: true);
  if (prev != null && d.year != prev.year) return '${d.year}';
  final month = _months[d.month - 1];
  final monthChanged = prev != null && d.month != prev.month;
  if (stepMs >= _day) {
    if (stepMs >= 28 * _day || monthChanged) return month;
    return '${d.day}';
  }
  final dayChanged = prev != null && (monthChanged || d.day != prev.day);
  if (dayChanged) return '${_weekdays[d.weekday - 1]} ${d.day} $month';
  return '${_pad(d.hour)}:${_pad(d.minute)}';
}

/// Full UTC date of a bar for the crosshair label: `Fri 27 Nov 2026 14:05`;
/// no time and no weekday from 1d up.
String formatCrosshairTime(int ms, int stepMs) {
  final d = DateTime.fromMillisecondsSinceEpoch(ms, isUtc: true);
  final date = '${d.day} ${_months[d.month - 1]} ${d.year}';
  if (stepMs >= _day) return date;
  return '${_weekdays[d.weekday - 1]} $date ${_pad(d.hour)}:${_pad(d.minute)}';
}

/// Months since year 0 of a UTC time.
int _monthNumber(double ms) {
  final d = DateTime.fromMillisecondsSinceEpoch(ms.toInt(), isUtc: true);
  return d.year * 12 + d.month - 1;
}

/// Indices in `first..last` of bars that start a new round interval, about
/// [minTimeLabelSpacing] px apart at [barWidth]. [xOf] gives a bar's x; only
/// bars with `0 <= x <= plotW` are kept. Ported from upstream `timeMarks`.
List<int> timeMarks(
  List<double> time,
  int count,
  int first,
  int last,
  double barWidth,
  double plotW,
  double Function(int index) xOf,
) {
  final out = <int>[];
  if (count == 0 || last < first) return out;
  final step = barStepMs(time, count);
  final minMs = minTimeLabelSpacing / barWidth * step;
  var kind = 0; // 0: fixed ms, 1: months, 2: years
  var k = _msIntervals.firstWhere(
    (iv) => iv >= minMs && iv >= step,
    orElse: () => 0,
  );
  if (k == 0) {
    kind = 1;
    k = _monthSteps.firstWhere((m) => m * _avgMonth >= minMs, orElse: () => 0);
    if (k == 0) {
      kind = 2;
      k = _yearSteps.firstWhere(
        (y) => y * 365.25 * _day >= minMs,
        orElse: () => 1000,
      );
    }
  }
  int bucket(double t) => switch (kind) {
    0 => (t / k).floor(),
    1 => (_monthNumber(t) / k).floor(),
    _ => ((_monthNumber(t) ~/ 12) / k).floor(),
  };
  var prevBucket = first > 0 ? bucket(time[first - 1]) : null;
  var lastX = double.negativeInfinity;
  for (var i = first; i <= last; i++) {
    final b = bucket(time[i]);
    if (b != prevBucket && i > 0) {
      final x = xOf(i);
      if (x >= 0 && x <= plotW && x - lastX >= minTimeLabelSpacing * 0.6) {
        out.add(i);
        lastX = x;
      }
    }
    prevBucket = b;
  }
  return out;
}
