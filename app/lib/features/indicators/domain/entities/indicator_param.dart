import 'package:equatable/equatable.dart';

/// The type of an indicator parameter.
enum ParamType { integer, decimal, toggle, choice }

/// A parameter value. Exactly one subtype per [ParamType].
sealed class ParamValue extends Equatable {
  const ParamValue();

  ParamType get type;

  @override
  bool get stringify => true;
}

final class IntParam extends ParamValue {
  const IntParam(this.value);
  final int value;
  @override
  ParamType get type => ParamType.integer;
  @override
  List<Object?> get props => [value];
}

final class DecimalParam extends ParamValue {
  const DecimalParam(this.value);
  final double value;
  @override
  ParamType get type => ParamType.decimal;
  @override
  List<Object?> get props => [value];
}

final class ToggleParam extends ParamValue {
  const ToggleParam(this.value);
  final bool value;
  @override
  ParamType get type => ParamType.toggle;
  @override
  List<Object?> get props => [value];
}

final class ChoiceParam extends ParamValue {
  const ChoiceParam(this.value);
  final String value;
  @override
  ParamType get type => ParamType.choice;
  @override
  List<Object?> get props => [value];
}

/// One parameter a module declares: its type, range or choices and default.
final class ParamSpec extends Equatable {
  const ParamSpec({
    required this.id,
    required this.label,
    required this.type,
    required this.defaultValue,
    this.minInt,
    this.maxInt,
    this.minDecimal,
    this.maxDecimal,
    this.choices = const [],
  });

  final String id;
  final String label;
  final ParamType type;
  final ParamValue defaultValue;
  final int? minInt;
  final int? maxInt;
  final double? minDecimal;
  final double? maxDecimal;
  final List<String> choices;

  /// Whether [value] has this parameter's type and lies in its range.
  bool accepts(ParamValue value) => switch (value) {
    IntParam(:final value) =>
      type == ParamType.integer &&
          (minInt == null || value >= minInt!) &&
          (maxInt == null || value <= maxInt!),
    DecimalParam(:final value) =>
      type == ParamType.decimal &&
          value.isFinite &&
          (minDecimal == null || value >= minDecimal!) &&
          (maxDecimal == null || value <= maxDecimal!),
    ToggleParam() => type == ParamType.toggle,
    ChoiceParam(:final value) =>
      type == ParamType.choice && choices.contains(value),
  };

  /// Reads typed-in text as a value of this parameter; null when it does not
  /// parse or is out of range.
  ParamValue? parse(String text) {
    final t = text.trim();
    final dec = double.tryParse(t.replaceAll(',', '.'));
    final whole = int.tryParse(t);
    final v = switch (type) {
      ParamType.integer => whole == null ? null : IntParam(whole),
      ParamType.decimal => dec == null ? null : DecimalParam(dec),
      ParamType.toggle => switch (t) {
        'true' => const ToggleParam(true),
        'false' => const ToggleParam(false),
        _ => null,
      },
      ParamType.choice => ChoiceParam(t),
    };
    return v != null && accepts(v) ? v : null;
  }

  @override
  List<Object?> get props => [
    id,
    label,
    type,
    defaultValue,
    minInt,
    maxInt,
    minDecimal,
    maxDecimal,
    choices,
  ];
}

/// A short form of [value] for a legend: `14`, `2.0`, `close`.
String paramText(ParamValue value) => switch (value) {
  IntParam(:final value) => '$value',
  DecimalParam(:final value) =>
    value == value.roundToDouble()
        ? value.toStringAsFixed(1)
        : '${double.parse(value.toStringAsFixed(4))}',
  ToggleParam(:final value) => value ? 'on' : 'off',
  ChoiceParam(:final value) => value,
};
