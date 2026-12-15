import 'package:flutter_test/flutter_test.dart';

import 'package:sandchart_mobile/features/market/presentation/widgets/market_text.dart';

void main() {
  test('basis points format as signed percent with two decimals', () {
    expect(formatChangeBp(184), '+1.84%');
    expect(formatChangeBp(-5), '-0.05%');
    expect(formatChangeBp(0), '0.00%');
    expect(formatChangeBp(10000), '+100.00%');
    expect(formatChangeBp(-1230), '-12.30%');
  });
}
