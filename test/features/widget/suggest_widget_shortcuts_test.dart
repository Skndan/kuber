import 'package:flutter_test/flutter_test.dart';
import 'package:kuber/core/money/money.dart';
import 'package:kuber/features/widget/domain/suggest_widget_shortcuts.dart';
import 'package:kuber/features/widget/domain/widget_shortcut.dart';
import 'package:kuber/product/db/schema/account.schema.dart';
import 'package:kuber/product/db/schema/category.schema.dart';
import 'package:kuber/product/db/schema/transaction.schema.dart';
import 'package:kuber/product/db/schema/transaction_kind.dart';

import '../../support/fixture.dart';

void main() {
  final cash =
      Account()
        ..id = 'cash'
        ..name = 'Cash'
        ..accountType =
            (AccountType()
              ..id = 2
              ..name = 'Cash');
  final food =
      Category()
        ..id = 'food'
        ..name = 'Food'
        ..type = CategoryType.debit;

  Transaction expense({
    required int rupees,
    String? merchant,
    String? description,
    String? paymentMode = 'Cash',
    Account? account,
    Category? category,
    TransactionKind kind = TransactionKind.expense,
    DateTime? at,
  }) =>
      Transaction()
        ..amount = rs(rupees)
        ..merchant = merchant
        ..description = description
        ..paymentMode = paymentMode
        ..account = account ?? cash
        ..category = category ?? food
        ..kind = kind
        ..createdAt = at ?? DateTime(2027, 1, 1);

  test('two identical Tea ₹15 cash expenses suggest Tea', () {
    final suggestions = suggestWidgetShortcuts(
      transactions: [
        expense(rupees: 15, merchant: 'Tea'),
        expense(rupees: 15, merchant: 'Tea'),
      ],
      pinned: const [],
    );
    expect(suggestions, hasLength(1));
    expect(suggestions.single.label, 'Tea');
    expect(suggestions.single.amount, rs(15));
    expect(suggestions.single.categoryId, 'food');
    expect(suggestions.single.accountId, 'cash');
  });

  test('a single expense is not suggested', () {
    expect(
      suggestWidgetShortcuts(
        transactions: [expense(rupees: 15, merchant: 'Tea')],
        pinned: const [],
      ),
      isEmpty,
    );
  });

  test('UPI expenses are ignored', () {
    expect(
      suggestWidgetShortcuts(
        transactions: [
          expense(rupees: 15, merchant: 'Tea', paymentMode: 'UPI'),
          expense(rupees: 15, merchant: 'Tea', paymentMode: 'UPI'),
        ],
        pinned: const [],
      ),
      isEmpty,
    );
  });

  test('a pinned match is excluded', () {
    final suggestions = suggestWidgetShortcuts(
      transactions: [
        expense(rupees: 15, merchant: 'Tea'),
        expense(rupees: 15, merchant: 'Tea'),
      ],
      pinned: [
        const WidgetShortcut(
          id: 's1',
          label: 'Tea',
          amount: Money.rupees(15),
          categoryId: 'food',
          accountId: 'cash',
        ),
      ],
    );
    expect(suggestions, isEmpty);
  });

  test('merchant wins over category name', () {
    final suggestions = suggestWidgetShortcuts(
      transactions: [
        expense(rupees: 15, merchant: 'Tea'),
        expense(rupees: 15, merchant: 'Tea'),
      ],
      pinned: const [],
    );
    expect(suggestions.single.label, 'Tea');
  });

  test('uses description, then category name, when merchant is empty', () {
    final byDescription = suggestWidgetShortcuts(
      transactions: [
        expense(rupees: 20, description: 'Bus'),
        expense(rupees: 20, description: 'Bus'),
      ],
      pinned: const [],
    );
    expect(byDescription.single.label, 'Bus');

    final byCategory = suggestWidgetShortcuts(
      transactions: [expense(rupees: 20), expense(rupees: 20)],
      pinned: const [],
    );
    expect(byCategory.single.label, 'Food');
  });

  test('returns at most 5 suggestions, most repeated first', () {
    final transactions = <Transaction>[];
    for (var i = 0; i < 6; i++) {
      for (var n = 0; n < i + 2; n++) {
        transactions.add(expense(rupees: 10 + i, merchant: 'Item$i'));
      }
    }
    final suggestions = suggestWidgetShortcuts(
      transactions: transactions,
      pinned: const [],
    );
    expect(suggestions, hasLength(5));
    expect(suggestions.first.label, 'Item5');
    expect(suggestions.map((s) => s.label), isNot(contains('Item0')));
  });
}
