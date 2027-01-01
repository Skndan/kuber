import 'package:flutter_test/flutter_test.dart';
import 'package:kuber/features/transaction/domain/transaction_draft.dart';
import 'package:kuber/product/db/schema/category.schema.dart';
import 'package:kuber/product/db/schema/transaction_kind.dart';

import '../../support/fixture.dart';

void main() {
  late Fixture f;
  late String accountId;
  late Category category;

  TransactionDraft draft(int amount) => TransactionDraft(
    accountId: accountId,
    categoryId: category.id,
    amount: rs(amount),
    createdAt: f.midMonth,
  );

  setUp(() async {
    f = await Fixture.create();
    accountId = (await f.addAccount(balance: 1000)).id;
    category = await f.addCategory();
    await f.addBudget();
    await f.createTransactions([draft(150), draft(50)]);
  });

  test('changing debit to credit corrects past transactions', () async {
    await f.saveCategory(category..type = CategoryType.credit);
    final rows = await f.transactions.watchAll(f.userId).first;
    expect((await f.account(accountId)).balance, rs(1200));
    expect(rows.map((t) => t.kind), everyElement(TransactionKind.income));
    expect((await f.activeBudget()).userBudget.spent, rs(0));

    for (final tx in rows) {
      await f.deleteTransaction(tx.id);
    }
    expect((await f.account(accountId)).balance, rs(1000));
  });

  test('changing debit to savings keeps the balance', () async {
    await f.addRawTransaction(category, 10);
    await f.saveCategory(category..type = CategoryType.savings);
    expect((await f.account(accountId)).balance, rs(800));
    expect((await f.activeBudget()).userBudget.spent, rs(0));
  });

  test('renaming a category leaves its transactions alone', () async {
    Future<List<DateTime>> stamps() async => [
      for (final t in await f.db.select(f.db.transactions).get()) t.updatedAt,
    ];
    final before = await stamps();
    await f.saveCategory(category..name = 'House');
    expect((await f.category(category.id)).name, 'House');
    expect(await stamps(), before);
  });

  test('a new category is saved', () async {
    final added = Category()..name = 'Food';
    await f.saveCategory(added);
    expect((await f.category(added.id)).name, 'Food');
  });

  test('changing a category type leaves its refunds as refunds', () async {
    await f.createTransactions([
      TransactionDraft(
        kind: TransactionKind.refund,
        accountId: accountId,
        categoryId: category.id,
        amount: rs(50),
        createdAt: f.midMonth,
      ),
    ]);
    await f.saveCategory(category..type = CategoryType.credit);
    final refund = (await f.transactions.watchAll(f.userId).first).firstWhere(
      (t) => t.kind == TransactionKind.refund,
    );
    expect(refund.kind, TransactionKind.refund);
    expect((await f.account(accountId)).balance, rs(1250));
  });
}
