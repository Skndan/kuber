import 'package:flutter_test/flutter_test.dart';
import 'package:kuber/features/transaction/domain/transaction_draft.dart';

void main() {
  TransactionDraft parse(Map<String, dynamic> extra) =>
      TransactionDraft.fromForm({
        'account': 3,
        'category': 7,
        'amount': '₹10',
        ...extra,
      });

  void expectNow(DateTime date) =>
      expect(DateTime.now().difference(date).inSeconds.abs(), lessThan(5));

  test('strips currency symbols and separators from the amount', () {
    final draft = parse({'amount': '₹1,250.50', 'merchant': 'Shop'});
    expect(draft.amount, 1250.50);
    expect(draft.accountId, 3);
    expect(draft.categoryId, 7);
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
