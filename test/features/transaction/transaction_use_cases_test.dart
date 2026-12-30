import 'package:kuber/features/transaction/domain/transaction_repository.dart';
import 'package:kuber/core/money/money.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kuber/features/transaction/domain/balance_delta.dart';
import 'package:kuber/features/transaction/domain/transaction_draft.dart';
import 'package:kuber/features/transaction/presentation/transaction_viewmodel.dart';
import 'package:kuber/product/db/schema/category.schema.dart';

import '../../support/fixture.dart';

void main() {
  late Fixture f;
  late String accountId;
  late String rent;
  late String food;

  setUp(() async {
    f = await Fixture.create();
    accountId = (await f.addAccount(balance: 1000)).id;
    final rentCategory = await f.addCategory();
    final foodCategory = await f.addCategory(name: 'Food');
    rent = rentCategory.id;
    food = foodCategory.id;
    await f.addBudget(tracked: [rentCategory, foodCategory]);
  });

  TransactionDraft draft({
    required int amount,
    String? categoryId,
    String? account,
    DateTime? at,
  }) => TransactionDraft(
    accountId: account ?? accountId,
    categoryId: categoryId ?? rent,
    amount: rs(amount),
    createdAt: at ?? f.midMonth,
  );

  Future<void> create(List<TransactionDraft> drafts) =>
      f.createTransactions(drafts);

  Future<String> seedTransaction({required int amount}) async {
    await create([draft(amount: amount)]);
    return (await f.transactions.watchAll(f.userId).first).single.id;
  }

  Future<Money> balance([String? id]) async =>
      (await f.account(id ?? accountId)).balance;
  Future<Money> spent() async => (await f.activeBudget()).userBudget.spent;

  TransactionViewModel viewModel() {
    final model = TransactionViewModel(
      transactions: f.transactions,
      accounts: f.accounts,
      categories: f.categories,
      session: f.session,
      createTransactions: f.createTransactions,
      updateTransaction: f.updateTransaction,
    );
    addTearDown(model.dispose);
    return model;
  }

  test('credit adds to the balance and other types subtract', () {
    expect(balanceDelta(CategoryType.credit, rs(10)), rs(10));
    expect(balanceDelta(CategoryType.savings, rs(10)), rs(-10));
    expect(balanceDelta(null, rs(10)), Money.zero);
  });

  test('creates one transaction and updates balance and budget', () async {
    await create([draft(amount: 200)]);
    expect(await f.count(f.db.transactions), 1);
    expect(await balance(), rs(800));
    expect(await spent(), rs(200));
  });

  test('applies every transaction in a batch to budgets', () async {
    await create([draft(amount: 200), draft(amount: 50, categoryId: food)]);
    expect(await spent(), rs(250));
  });

  test(
    'editing the amount moves balance and budget by the difference',
    () async {
      final id = await seedTransaction(amount: 200);
      final updated = await f.updateTransaction(id, draft(amount: 300));
      expect(updated.amount, rs(300));
      expect(await balance(), rs(700));
      expect(await spent(), rs(300));
    },
  );

  test('lowering the amount gives the difference back', () async {
    final id = await seedTransaction(amount: 200);
    await f.updateTransaction(id, draft(amount: 50));
    expect(await balance(), rs(950));
    expect(await spent(), rs(50));
  });

  test(
    'moving a transaction to another account restores the old one',
    () async {
      final other = (await f.addAccount(balance: 500)).id;
      final id = await seedTransaction(amount: 200);
      await f.updateTransaction(id, draft(amount: 200, account: other));
      expect(await balance(), rs(1000));
      expect(await balance(other), rs(300));
      expect(await spent(), rs(200));
    },
  );

  test('rolls back everything when one draft fails', () async {
    await expectLater(
      create([draft(amount: 200), draft(amount: 50, account: 'missing')]),
      throwsException,
    );
    expect(await f.count(f.db.transactions), 0);
    expect(await balance(), rs(1000));
    expect(await spent(), rs(0));
  });

  test('the form preselects a real account', () async {
    final model = viewModel();
    await model.initForm.execute(null);
    expect(model.accountId, accountId);
  });

  test('the edit form preselects the transaction account', () async {
    final other = (await f.addAccount()).id;
    await create([draft(amount: 20, account: other)]);
    final tx = (await f.transactions.watchAll(f.userId).first).single;
    final model = viewModel();
    await model.initForm.execute(tx);
    expect(model.accountId, other);
    expect(model.step, 1);
    expect(model.currentEntry['createdAt'], f.midMonth);
  });

  test('skipped categories are left out when saving', () async {
    final model = viewModel();
    await model.initForm.execute(null);
    model.categoryList.forEach(model.selectCategory);
    model.setDefaultTransactions();
    model.currentStep = 1;
    model.storeCurrentEntry({
      'amount': '₹40',
      'account': accountId,
      'createdAt': f.midMonth,
    });
    await model.save.execute(null);
    expect(model.save.completed, isTrue);
    expect(await f.count(f.db.transactions), 1);
    expect(await balance(), rs(960));
  });

  test('changing the category moves the spending', () async {
    final pay = await f.addCategory(name: 'Pay', type: CategoryType.credit);
    final id = await seedTransaction(amount: 200);
    await f.updateTransaction(id, draft(amount: 200, categoryId: food));
    final limits = {
      for (final c in (await f.activeBudget()).categoryBudget!)
        c.category.id: c.categoryBudget.spent,
    };
    expect(limits, {rent: rs(0), food: rs(200)});
    await f.updateTransaction(id, draft(amount: 200, categoryId: pay.id));
    expect(await balance(), rs(1200));
    expect(await spent(), rs(0));
  });

  test('moving the date out of the period removes the spending', () async {
    final id = await seedTransaction(amount: 200);
    final before = DateTime(f.midMonth.year, f.midMonth.month - 1, 15);
    await f.updateTransaction(id, draft(amount: 200, at: before));
    expect(await spent(), rs(0));
    expect(await balance(), rs(800));
  });

  test('a failed edit keeps the old values', () async {
    final id = await seedTransaction(amount: 200);
    await expectLater(
      f.updateTransaction(id, draft(amount: 500, account: 'missing')),
      throwsException,
    );
    expect(await balance(), rs(800));
    expect(await spent(), rs(200));
  });

  test('deleting restores balance and budget once', () async {
    final id = await seedTransaction(amount: 200);
    await f.deleteTransaction(id);
    expect(await balance(), rs(1000));
    expect(await spent(), rs(0));
    expect(await f.transactions.get(id), isNull);
    final row = await f.db.select(f.db.transactions).getSingle();
    expect(row.deletedAt, isNotNull);
    await expectLater(
      f.deleteTransaction(id),
      throwsA(isA<TransactionNotFoundException>()),
    );
    await expectLater(
      f.transactions.delete(id),
      throwsA(isA<TransactionNotFoundException>()),
    );
    await expectLater(
      f.updateTransaction(id, draft(amount: 5)),
      throwsA(isA<TransactionNotFoundException>()),
    );
    expect(await balance(), rs(1000));
  });

  test('amounts must be positive', () async {
    await expectLater(create([draft(amount: 0)]), throwsFormatException);
    final id = await seedTransaction(amount: 10);
    await expectLater(
      f.updateTransaction(id, draft(amount: -5)),
      throwsFormatException,
    );
    expect(await balance(), rs(990));
  });

  test('changing the category in the edit form keeps the entry', () async {
    final id = await seedTransaction(amount: 200);
    final model = viewModel();
    await model.initForm.execute(await f.transactions.get(id));
    model.step = 0;
    model.changeCategory(await f.category(food), {'amount': '₹250'});
    expect(model.step, 1);
    expect(model.selectedCategories.single.id, food);
    expect(model.currentEntry['category'], food);
    expect(model.currentEntry['amount'], '₹250');
    expect(model.currentEntry['account'], accountId);
  });
}
