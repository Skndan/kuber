import 'package:kuber/core/money/money.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kuber/features/transaction/domain/transaction_draft.dart';

void main() {
  TransactionDraft parse(Map<String, dynamic> extra) =>
      TransactionDraft.fromForm({
        'account': 'acc',
        'category': 'cat',
        'amount': '₹10',
        ...extra,
      });

  void expectNow(DateTime date) =>
      expect(DateTime.now().difference(date).inSeconds.abs(), lessThan(5));

  test('strips currency symbols and separators from the amount', () {
    final draft = parse({'amount': '₹1,250.50', 'merchant': 'Shop'});
    expect(draft.amount, const Money(125050));
    expect(draft.accountId, 'acc');
    expect(draft.categoryId, 'cat');
    expect(draft.merchant, 'Shop');
  });

  test('keeps a valid date', () {
    final date = DateTime(2026, 5, 4, 10);
    expect(parse({'createdAt': date}).createdAt, date);
  });

  test('falls back to now for a missing or invalid date', () {
    expectNow(parse({}).createdAt);
    expectNow(parse({'createdAt': 'not a date'}).createdAt);
  });

  test('rejects a missing account or amount', () {
    expect(() => parse({'account': null}), throwsFormatException);
    expect(() => parse({'amount': null}), throwsFormatException);
  });
}
