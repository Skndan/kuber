import 'package:flutter_test/flutter_test.dart';
import 'package:kuber/core/cache/local_manager.dart';
import 'package:kuber/features/widget/data/prefs_widget_shortcut_repository.dart';
import 'package:kuber/features/widget/domain/log_widget_shortcut_use_case.dart';
import 'package:kuber/features/widget/domain/widget_shortcut.dart';
import 'package:kuber/product/db/schema/account.schema.dart';
import 'package:kuber/product/db/schema/category.schema.dart';

import '../../support/fixture.dart';

void main() {
  late Fixture f;
  late PrefsWidgetShortcutRepository shortcuts;
  late LogWidgetShortcutUseCase log;
  late String accountId;
  late String foodId;

  setUp(() async {
    f = await Fixture.create();
    await f.session.markLoggedIn();
    shortcuts = PrefsWidgetShortcutRepository(LocalManager.instance);
    log = LogWidgetShortcutUseCase(
      shortcuts: shortcuts,
      accounts: f.accounts,
      categories: f.categories,
      session: f.session,
      createTransactions: f.createTransactions,
    );

    final cash = await f.addAccount(balance: 100);
    cash.accountType =
        AccountType()
          ..id = 2
          ..name = 'Cash';
    await f.accounts.save(cash, userId: f.userId);
    accountId = cash.id;

    final food = await f.addCategory(name: 'Food');
    foodId = food.id;
    await f.addBudget(tracked: [food]);

    await shortcuts.save([
      WidgetShortcut.validated(
        id: 'tea',
        label: 'Tea',
        amount: rs(15),
        categoryId: foodId,
        accountId: accountId,
      ),
    ]);
  });

  Future<int> expenseCount() async =>
      (await f.transactions.watchAll(f.userId).first).length;

  test('one tap saves a cash expense and lowers the cash balance', () async {
    await log('tea');

    final saved = (await f.transactions.watchAll(f.userId).first).single;
    expect(saved.amount, rs(15));
    expect(saved.paymentMode, 'Cash');
    expect(saved.merchant, 'Tea');
    expect(saved.description, 'Tea');
    expect(saved.category?.id, foodId);
    expect(saved.account?.id, accountId);
    expect((await f.account(accountId)).balance, rs(85));
    expect((await f.activeBudget()).userBudget.spent, rs(15));
  });

  test('a second tap within 1500 ms does not save again', () async {
    await log('tea');
    await log('tea');
    expect(await expenseCount(), 1);
    expect((await f.account(accountId)).balance, rs(85));
  });

  test('a missing category fails and leaves the balance unchanged', () async {
    await shortcuts.save([
      WidgetShortcut.validated(
        id: 'tea',
        label: 'Tea',
        amount: rs(15),
        categoryId: 'gone',
        accountId: accountId,
      ),
    ]);

    await expectLater(log('tea'), throwsFormatException);
    expect(await expenseCount(), 0);
    expect((await f.account(accountId)).balance, rs(100));
  });

  test('a logged-out session does not save', () async {
    await f.session.clear();
    await expectLater(log('tea'), throwsFormatException);
    expect(await expenseCount(), 0);
    expect((await f.account(accountId)).balance, rs(100));
  });

  test('a missing shortcut fails', () async {
    await expectLater(log('missing'), throwsFormatException);
    expect(await expenseCount(), 0);
  });

  test('a non-cash account fails', () async {
    final bank = await f.addAccount(balance: 100);
    bank
      ..name = 'Bank'
      ..accountType =
          (AccountType()
            ..id = 4
            ..name = 'Savings Account');
    await f.accounts.save(bank, userId: f.userId);
    await shortcuts.save([
      WidgetShortcut.validated(
        id: 'tea',
        label: 'Tea',
        amount: rs(15),
        categoryId: foodId,
        accountId: bank.id,
      ),
    ]);

    await expectLater(log('tea'), throwsFormatException);
    expect(await expenseCount(), 0);
  });

  test('a credit category fails', () async {
    final pay = await f.addCategory(name: 'Pay', type: CategoryType.credit);
    await shortcuts.save([
      WidgetShortcut.validated(
        id: 'tea',
        label: 'Tea',
        amount: rs(15),
        categoryId: pay.id,
        accountId: accountId,
      ),
    ]);

    await expectLater(log('tea'), throwsFormatException);
    expect(await expenseCount(), 0);
  });
}
