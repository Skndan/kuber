import 'package:flutter_test/flutter_test.dart';
import 'package:kuber/core/cache/local_manager.dart';
import 'package:kuber/features/budget/data/prefs_budget_alert_log.dart';
import 'package:kuber/features/budget/domain/check_budget_alerts_use_case.dart';
import 'package:kuber/features/profile/data/prefs_settings_repository.dart';
import 'package:kuber/features/transaction/domain/create_transactions_use_case.dart';
import 'package:kuber/features/transaction/domain/transaction_draft.dart';

import '../../support/fixture.dart';

class FakeBudgetAlerts implements BudgetAlertNotifier {
  final shown = <({String title, String body})>[];

  @override
  Future<void> show({required String title, required String body}) async {
    shown.add((title: title, body: body));
  }
}

void main() {
  late Fixture f;
  late FakeBudgetAlerts alerts;
  late PrefsSettingsRepository settings;
  late CheckBudgetAlertsUseCase check;

  setUp(() async {
    f = await Fixture.create();
    alerts = FakeBudgetAlerts();
    settings = PrefsSettingsRepository(LocalManager.instance);
    check = CheckBudgetAlertsUseCase(
      settings: settings,
      activeBudgets: f.activeBudgets,
      alerts: alerts,
      log: PrefsBudgetAlertLog(LocalManager.instance),
    );
  });

  Future<void> spend(int amount) async {
    final account = await f.addAccount();
    final category =
        (await f.categories.getAll(f.userId)).firstOrNull ??
        await f.addCategory();
    await f.createTransactions([
      TransactionDraft(
        accountId: account.id,
        categoryId: category.id,
        amount: rs(amount),
        createdAt: f.midMonth,
      ),
    ]);
  }

  test('the budget alerts switch off sends nothing', () async {
    await f.addBudget(planned: 1000);
    await spend(600);
    await check();
    expect(alerts.shown, isEmpty);
  });

  test('crossing the alert level sends one budget alert', () async {
    await settings.setBudgetAlert(true);
    await f.addBudget(planned: 1000);
    await spend(600);
    await check();
    expect(alerts.shown, hasLength(1));
    expect(alerts.shown.single.title, contains('Monthly'));

    await check();
    expect(alerts.shown, hasLength(1));
  });

  test('dropping back under the alert level can alert again later', () async {
    await settings.setBudgetAlert(true);
    await f.addBudget(planned: 1000);
    await spend(600);
    await check();
    expect(alerts.shown, hasLength(1));

    final tx = (await f.transactions.watchAll(f.userId).first).single;
    await f.deleteTransaction(tx.id);
    await check();

    await spend(600);
    await check();
    expect(alerts.shown, hasLength(2));
  });

  test('saving an expense checks budget alerts', () async {
    await settings.setBudgetAlert(true);
    await f.addBudget(planned: 1000);
    final account = await f.addAccount();
    final category = await f.addCategory();
    final create = CreateTransactionsUseCase(
      transactions: f.transactions,
      accounts: f.accounts,
      ensurePeriods: f.ensurePeriods,
      session: f.session,
      runInTransaction: f.db.transaction,
      checkBudgetAlerts: check,
    );
    await create([
      TransactionDraft(
        accountId: account.id,
        categoryId: category.id,
        amount: rs(600),
        createdAt: f.midMonth,
      ),
    ]);
    expect(alerts.shown, hasLength(1));
  });

  test('a category limit at the alert level is included', () async {
    await settings.setBudgetAlert(true);
    final food = await f.addCategory(name: 'Food');
    await f.addBudget(planned: 1000, tracked: [food]);
    final account = await f.addAccount();
    await f.createTransactions([
      TransactionDraft(
        accountId: account.id,
        categoryId: food.id,
        amount: rs(600),
        createdAt: f.midMonth,
      ),
    ]);
    await check();
    expect(alerts.shown.any((item) => item.title.contains('Food')), isTrue);
  });
}
