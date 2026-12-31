import 'package:flutter_test/flutter_test.dart';
import 'package:kuber/core/extensions/string_extension.dart';
import 'package:kuber/core/ids/new_id.dart';
import 'package:kuber/core/money/money.dart';
import 'package:kuber/core/money/money_input_formatter.dart';

void main() {
  test('parses exact paise', () {
    expect(Money.parse('₹1,250.50'), const Money(125050));
    expect(Money.parse('0.1') + Money.parse('0.2'), const Money(30));
    expect(Money.parse('.5'), const Money(50));
    expect(Money.parse('5.'), const Money(500));
    expect(Money.parse('-20'), const Money(-2000));
  });

  test('rejects anything that is not an amount', () {
    for (final text in ['', '-', '.', 'abc', 'null', '1.234', '1.2.3']) {
      expect(Money.tryParse(text), isNull, reason: text);
      expect(() => Money.parse(text), throwsFormatException, reason: text);
    }
  });

  test('formats for display and for input', () {
    expect(const Money(125050).toAmount, '₹1,250.50');
    expect(const Money(-5).toAmount, '-₹0.05');
    expect(const Money(125050).toWholeAmount, '₹1,251');
    expect(const Money.rupees(109500).toWholeAmount, '₹1,09,500');
    expect(const Money(20000).toInput, '200');
    expect(const Money(-20005).toInput, '-200.05');
  });

  test('orders amounts', () {
    expect(const Money(1) < const Money(2), isTrue);
    expect(const Money(2) > const Money(1), isTrue);
  });

  test('ratio is safe when the total is zero', () {
    expect(const Money(50).ratioOf(const Money(200)), 0.25);
    expect(Money.zero.ratioOf(Money.zero), 0);
    expect(const Money(1).ratioOf(Money.zero), 1);
  });

  test('input allows two decimals and an optional minus', () {
    String type(String text, {bool allowNegative = false}) =>
        MoneyInputFormatter(allowNegative: allowNegative)
            .formatEditUpdate(
              const TextEditingValue(text: 'old'),
              TextEditingValue(text: text),
            )
            .text;
    expect(type('12.34'), '12.34');
    expect(type('12.345'), 'old');
    expect(type('-5'), 'old');
    expect(type('-5', allowNegative: true), '-5');
    expect(type('1234567890'), 'old');
  });

  test('ids are unique UUIDs', () {
    expect({for (var i = 0; i < 100; i++) newId()}, hasLength(100));
    expect(newId(), hasLength(36));
  });
}
