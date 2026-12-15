/// Reads a decimal price such as `42000.5` as ticks of [scale] decimals,
/// exactly (no floating point). Returns `null` for anything else, or when it
/// has more decimals than [scale].
int? parseTicks(String text, int scale) {
  final match = RegExp(r'^(-?)(\d+)(?:\.(\d+))?$').firstMatch(text.trim());
  if (match == null) return null;
  final frac = match.group(3) ?? '';
  if (frac.length > scale) return null;
  final digits = '${match.group(2)}${frac.padRight(scale, '0')}';
  final value = int.tryParse(digits);
  if (value == null) return null;
  return match.group(1) == '-' ? -value : value;
}
