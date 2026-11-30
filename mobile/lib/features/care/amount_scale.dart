import 'dart:math' as math;

/// Preserves the legacy amount picker's decimal orders and null position.
class AmountScale {
  static double? value(double position) {
    if (position < 0) return null;
    final index = position.floor();
    final offset = position - index;
    if (index == 0) return offset;
    final base = math.pow(10, (index - 1) ~/ 9).toDouble();
    return double.parse(
      (base * (((index - 1) % 9 + 1) + offset)).toStringAsFixed(1),
    );
  }

  static double position(double? value) {
    if (value == null || !value.isFinite || value < 0) return -1;
    if (value < 1) return value.clamp(0, 1);
    final exponent = (math.log(value) / math.ln10).floor();
    return (9 * exponent + value / math.pow(10, exponent))
        .clamp(0, 46)
        .toDouble();
  }
}
