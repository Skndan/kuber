import 'package:flutter_test/flutter_test.dart';
import 'package:kuber/core/cache/local_manager.dart';
import 'package:kuber/features/home/domain/home_insights.dart';
import 'package:kuber/features/onboarding/data/prefs_onboarding_draft_repository.dart';
import 'package:kuber/features/onboarding/domain/complete_onboarding_use_case.dart';
import 'package:kuber/features/onboarding/domain/onboarding_draft.dart';
import 'package:kuber/features/transaction/domain/transaction_draft.dart';
import 'package:kuber/product/db/schema/category.schema.dart';
import 'package:kuber/product/db/schema/transaction_kind.dart';

import '../../support/fixture.dart';

void main() {
  test('every total agrees after onboarding, income, spending and a transfer',
      () async {
    final f = await Fixture.create();
    final now = DateTime.now();
    await CompleteOnboardingUseCase(
      users: f.users,
      session: f.session,
      categories: f.categories,
      accounts: f.accounts,
      settings: f.settings,
      saveBudget: f.saveBudget,
      createTransactions: f.createTransactions,
      drafts: PrefsOnboardingDraftRepository(LocalManager.instance),
      runInTransaction: f.db.transaction,
    )(
      OnboardingDraft()
        ..areas = {'Groceries'}
        ..accounts = [
          DraftAccount(StarterAccount.cash, amount: rs(10000)),
          DraftAccount(StarterAccount.bank),
        ]
        ..monthlyBudget = rs(10000)
        ..firstExpense = (
          amount: rs(10),
          category: 'Groceries',
          account: 'cash',
          at: now,
        ),
    );
    final ids = {
      for (final a in await f.accounts.getAll(f.userId)) a.name: a.id,
    };
    final cash = ids['Cash']!;
    final bank = ids['Bank account']!;
    final food = (await f.categories.getAll(
      f.userId,
    )).firstWhere((c) => c.name == 'Groceries');
    final pay = await f.addCategory(name: 'Pay', type: CategoryType.credit);

    await f.createTransactions([
      TransactionDraft(
        accountId: cash,
        categoryId: pay.id,
        amount: rs(25000),
        createdAt: now,
      ),
      TransactionDraft(
        accountId: cash,
        categoryId: food.id,
        amount: rs(25),
        createdAt: now,
      ),
      TransactionDraft(
        kind: TransactionKind.transfer,
        accountId: cash,
        toAccountId: bank,
        amount: rs(5000),
        createdAt: now,
      ),
    ]);

    final rows = await f.transactions.watchAll(f.userId).first;
    expect(moneyHeld(await f.accounts.getAll(f.userId)).have, rs(34965));
    expect((await f.account(cash)).balance, rs(29965));
    expect((await f.account(bank)).balance, rs(5000));
    expect(totalSpend(rows), rs(35));
    expect(totalIncome(rows), rs(25000));
    expect((await f.activeBudgets(now)).single.userBudget.spent, rs(35));
  });
}
