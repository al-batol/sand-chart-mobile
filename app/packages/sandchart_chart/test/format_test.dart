import 'package:flutter_test/flutter_test.dart';
import 'package:sandchart_chart/sandchart_chart.dart';

// Expected values computed by hand, never by the code under test (AGENTS.md).
void main() {
  group('formatTicks', () {
    test('places the decimal point by scale', () {
      expect(formatTicks(4250012, 2), '42500.12');
      expect(formatTicks(1, 8), '0.00000001');
      expect(formatTicks(100, 2), '1.00');
    });

    test('scale 0 prints the integer', () {
      expect(formatTicks(42, 0), '42');
    });

    test('negative values keep the sign before the zero', () {
      expect(formatTicks(-5, 3), '-0.005');
      expect(formatTicks(-12345, 2), '-123.45');
    });

    test('int64 extremes stay exact', () {
      expect(formatTicks(9223372036854775807, 8), '92233720368.54775807');
      expect(formatTicks(-9223372036854775808, 8), '-92233720368.54775808');
    });

    test('negative scale is refused', () {
      expect(() => formatTicks(1, -1), throwsArgumentError);
    });
  });
}
