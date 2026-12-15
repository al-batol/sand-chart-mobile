import 'package:equatable/equatable.dart';

/// A price typed by the user, as exact ticks: `42000.5` is `420005` at scale 1.
/// Never goes through `double`.
final class DecimalPrice extends Equatable {
  const DecimalPrice(this.ticks, this.scale);

  final int ticks;
  final int scale;

  /// The largest integer both Dart on the web and the engine keep exactly.
  static const int maxTicks = 9007199254740991; // 2^53 - 1

  /// The engine supports up to 18 decimals.
  static const int maxScale = 18;

  static final RegExp _pattern = RegExp(r'^(\d+)(?:[.,](\d*))?$');

  /// Reads `123`, `123.45` or `123,45`. Returns `null` for anything else, for
  /// zero, or past [maxTicks] / [maxScale].
  static DecimalPrice? tryParse(String text) {
    final match = _pattern.firstMatch(text.trim());
    if (match == null) return null;
    final whole = match.group(1)!;
    final fraction = match.group(2) ?? '';
    if (fraction.length > maxScale) return null;
    final digits = (whole + fraction).replaceFirst(RegExp('^0+'), '');
    if (digits.isEmpty || digits.length > 16) {
      return null; // zero, or more digits than 2^53 can hold
    }
    final ticks = int.parse(digits);
    if (ticks > maxTicks) return null;
    return DecimalPrice(ticks, fraction.length);
  }

  @override
  List<Object?> get props => [ticks, scale];
}
