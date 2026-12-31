import 'package:flutter_test/flutter_test.dart';
import 'package:kuber/core/money/money.dart';
import 'package:kuber/features/budget/domain/budget_spending.dart';
import 'package:kuber/product/db/schema/budget.schema.dart';
import 'package:kuber/product/db/schema/category.schema.dart';
import 'package:kuber/product/db/schema/transaction.schema.dart';

import '../../support/fixture.dart';

void main() {
  late Fixture f;
  setUp(() async => f = await Fixture.create());

  Future<Money> spent() async => (await f.activeBudget()).userBudget.spent;

  test('an open budget counts debit and debt only', () async {
    await f.addBudget();
    for (final type in CategoryType.values) {
      await f.addRawTransaction(
        await f.addCategory(name: type.name, type: type),
        10,
      );
    }
    expect(await spent(), rs(20));
    expect((await f.activeBudget()).untrackedSpent, Money.zero);
  });

  test('a budget with categories counts only those, without credit', () async {
    final rent = await f.addCategory();
    final fund = await f.addCategory(name: 'Fund', type: CategoryType.savings);
    final pay = await f.addCategory(name: 'Pay', type: CategoryType.credit);
    await f.addBudget(tracked: [rent, fund, pay]);
    for (final c in [rent, fund, pay, await f.addCategory(name: 'Food')]) {
      await f.addRawTransaction(c, 10);
    }
    final d = await f.activeBudget();
    expect(d.userBudget.spent, rs(20));
    expect(d.untrackedSpent, rs(10));
    expect(
      {
        for (final c in d.categoryBudget!)
          c.category.id: c.categoryBudget.spent,
      },
      {rent.id: rs(10), fund.id: rs(10), pay.id: rs(0)},
    );
  });

  test('untracked debit and debt sit outside a tracked budget', () async {
    final rent = await f.addCategory();
    final food = await f.addCategory(name: 'Food');
    final loan = await f.addCategory(name: 'Loan', type: CategoryType.debt);
    final pay = await f.addCategory(name: 'Pay', type: CategoryType.credit);
    await f.addBudget(tracked: [rent]);
    await f.addRawTransaction(rent, 40);
    await f.addRawTransaction(food, 60);
    await f.addRawTransaction(loan, 15);
    await f.addRawTransaction(pay, 900);
    final d = await f.activeBudget();
    expect(d.userBudget.spent, rs(40));
    expect(d.untrackedSpent, rs(75));
  });

  test('daily budgets count the whole day', () async {
    final rent = await f.addCategory();
    await f.saveBudget(
      Budget()
        ..period = 'daily'
        ..planned = rs(100),
    );
    final now = DateTime.now();
    await f.addRawTransaction(
      rent,
      30,
      at: DateTime(now.year, now.month, now.day, 23, 59),
    );
    final d = (await f.activeBudgets(now)).single;
    expect(d.userBudget.spent, rs(30));
  });

  test('overlapping budgets each count their own period', () async {
    final rent = await f.addCategory();
    final now = DateTime(2026, 6, 10);
    for (final period in ['daily', 'monthly']) {
      await f.saveBudget(Budget()..period = period, now: now);
    }
    await f.addRawTransaction(rent, 10, at: now);
    await f.addRawTransaction(rent, 5, at: DateTime(2026, 6, 1));
    await f.addRawTransaction(rent, 7, at: DateTime(2026, 6, 30, 12));
    final active = await f.activeBudgets(now, now: now);
    expect(
      {for (final d in active) d.budget!.period: d.userBudget.spent},
      {'daily': rs(10), 'monthly': rs(22)},
    );
  });

  test('transactions without a category type never count', () async {
    final d = await f.addBudget();
    final tx = Transaction()..createdAt = f.midMonth;
    expect(countsToward(d, tx), isFalse);
    tx.category = Category();
    expect(countsToward(d, tx), isFalse);
  });

  test('there are no budgets on a date without any', () async {
    expect(await f.activeBudgets(DateTime(2000)), isEmpty);
  });
}
