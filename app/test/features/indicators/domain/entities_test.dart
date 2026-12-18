import 'package:flutter_test/flutter_test.dart';

import 'package:sandchart_mobile/features/indicators/domain/entities/indicator_param.dart';
import 'package:sandchart_mobile/features/indicators/domain/usecases/chart_indicator_usecases.dart';

import '../fixtures.dart';

void main() {
  group('ParamSpec.accepts', () {
    test('integers in range only', () {
      expect(periodSpec.accepts(const IntParam(1)), isTrue);
      expect(periodSpec.accepts(const IntParam(500)), isTrue);
      expect(periodSpec.accepts(const IntParam(0)), isFalse);
      expect(periodSpec.accepts(const IntParam(501)), isFalse);
      expect(periodSpec.accepts(const DecimalParam(5)), isFalse);
    });

    test('decimals in range and finite', () {
      const k = ParamSpec(
        id: 'k',
        label: 'K',
        type: ParamType.decimal,
        defaultValue: DecimalParam(2),
        minDecimal: 0.5,
        maxDecimal: 4,
      );
      expect(k.accepts(const DecimalParam(0.5)), isTrue);
      expect(k.accepts(const DecimalParam(4.01)), isFalse);
      expect(k.accepts(const DecimalParam(double.nan)), isFalse);
    });

    test('choices from the list only', () {
      expect(sourceSpec.accepts(const ChoiceParam('open')), isTrue);
      expect(sourceSpec.accepts(const ChoiceParam('high')), isFalse);
    });
  });

  group('ParamSpec.parse', () {
    test('reads integers and refuses junk or out of range', () {
      expect(periodSpec.parse(' 21 '), const IntParam(21));
      expect(periodSpec.parse('2.5'), isNull);
      expect(periodSpec.parse('abc'), isNull);
      expect(periodSpec.parse('0'), isNull);
    });

    test('reads decimals with a comma too', () {
      const k = ParamSpec(
        id: 'k',
        label: 'K',
        type: ParamType.decimal,
        defaultValue: DecimalParam(2),
      );
      expect(k.parse('2,5'), const DecimalParam(2.5));
      expect(k.parse('3'), const DecimalParam(3));
      expect(k.parse(''), isNull);
    });
  });

  test('paramText', () {
    expect(paramText(const IntParam(14)), '14');
    expect(paramText(const DecimalParam(2)), '2.0');
    expect(paramText(const DecimalParam(0.015)), '0.015');
    expect(paramText(const ToggleParam(true)), 'on');
    expect(paramText(const ChoiceParam('close')), 'close');
  });

  test('indicatorLabel lists non-toggle parameter values', () {
    expect(indicatorLabel(sma20, smaMeta), 'SMA 20 close');
    expect(indicatorLabel(rsi14, rsiMeta), 'RSI 14');
    expect(indicatorLabel(rsi14, null), 'builtin.rsi');
  });

  test('meta helpers', () {
    expect(smaMeta.hasOwnPane, isFalse);
    expect(rsiMeta.hasOwnPane, isTrue);
    expect(smaMeta.param('period'), periodSpec);
    expect(smaMeta.param('nope'), isNull);
    expect(catalog.byId('builtin.rsi'), rsi);
    expect(catalog.byId('x'), isNull);
  });

  test('ChartIndicator.copyWith keeps identity fields', () {
    final hidden = sma20.copyWith(hidden: true);
    expect(hidden.instance, 'i1');
    expect(hidden.params, sma20.params);
    expect(hidden.hidden, isTrue);
  });
}
