import 'package:flutter_test/flutter_test.dart';
import 'package:kuber/features/transaction/domain/balance_delta.dart';
import 'package:kuber/features/transaction/domain/transaction_draft.dart';
import 'package:kuber/features/transaction/presentation/transaction_viewmodel.dart';
import 'package:kuber/product/db/schema/category.schema.dart';

import '../../support/fixture.dart';

void main() {
  late Fixture f;
  late int accountId;
  late int rent;
  late int food;
  late int userBudgetId;

  setUp(() async {
    f = await Fixture.create();
    // Burn id 1 so tests catch a hardcoded account id.
    final unused = await f.addAccount();
    await f.db.write(() => f.db.account.delete(unused.id));
    accountId = (await f.addAccount(balance: 1000)).id;
    final rentCategory = await f.addCategory();
    final foodCategory = await f.addCategory(name: 'Food');
    rent = rentCategory.id;
    food = foodCategory.id;
    userBudgetId =
        (await f.addBudget(
          tracked: [rentCategory, foodCategory],
        )).userBudget.id;
  });

  TransactionDraft draft({
    required double amount,
    int? categoryId,
    int? account,
  }) => TransactionDraft(
    accountId: account ?? accountId,
    categoryId: categoryId ?? rent,
    amount: amount,
    createdAt: f.midMonth,
  );

  Future<void> create(List<TransactionDraft> drafts) =>
      f.createTransactions(drafts);

  Future<int> seedTransaction({required double amount}) async {
    await create([draft(amount: amount)]);
    return (await f.transactions.watchAll(f.userId).first).single.id;
  }

  Future<double?> balance([int? id]) async =>
      (await f.db.account.get(id ?? accountId))!.balance;
  Future<double> spent() async =>
      (await f.db.userBudget.get(userBudgetId))!.spent;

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
    expect(balanceDelta(CategoryType.credit, 10), 10);
    expect(balanceDelta(CategoryType.savings, 10), -10);
    expect(balanceDelta(null, 10), 0);
  });

  test('creates one transaction and updates balance and budget', () async {
    await create([draft(amount: 200)]);
    expect(await f.db.transaction.count(), 1);
    expect(await balance(), 800);
    expect(await spent(), 200);
  });

  test('applies every transaction in a batch to budgets', () async {
    await create([draft(amount: 200), draft(amount: 50, categoryId: food)]);
    expect(await spent(), 250);
  });

  test(
    'editing the amount moves balance and budget by the difference',
    () async {
      final id = await seedTransaction(amount: 200);
      final updated = await f.updateTransaction(id, draft(amount: 300));
      expect(updated.amount, 300);
      expect(await balance(), 700);
      expect(await spent(), 300);
    },
  );

  test('lowering the amount gives the difference back', () async {
    final id = await seedTransaction(amount: 200);
    await f.updateTransaction(id, draft(amount: 50));
    expect(await balance(), 950);
    expect(await spent(), 50);
  });

  test(
    'moving a transaction to another account restores the old one',
    () async {
      final other = (await f.addAccount(balance: 500)).id;
      final id = await seedTransaction(amount: 200);
      await f.updateTransaction(id, draft(amount: 200, account: other));
      expect(await balance(), 1000);
      expect(await balance(other), 300);
      expect(await spent(), 200);
    },
  );

  test('rolls back everything when one draft fails', () async {
    await expectLater(
      create([draft(amount: 200), draft(amount: 50, account: 999)]),
      throwsException,
    );
    expect(await f.db.transaction.count(), 0);
    expect(await balance(), 1000);
    expect(await spent(), 0);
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
    expect(await f.db.transaction.count(), 1);
    expect(await balance(), 960);
  });
}
