/// Formats integer ticks exactly, as desktop's `format.ts` does: no floating
/// point ever touches a price.
///
/// `formatTicks(4250012, 2)` gives `42500.12`; `formatTicks(-5, 3)` gives
/// `-0.005`.
String formatTicks(int ticks, int scale) {
  if (scale < 0) throw ArgumentError.value(scale, 'scale', 'must be >= 0');
  if (scale == 0) return ticks.toString();
  final negative = ticks < 0;
  // Work on the digits as a string so the int64 minimum is handled too.
  var digits = ticks.toString();
  if (negative) digits = digits.substring(1);
  digits = digits.padLeft(scale + 1, '0');
  final whole = digits.substring(0, digits.length - scale);
  final frac = digits.substring(digits.length - scale);
  return '${negative ? '-' : ''}$whole.$frac';
}
