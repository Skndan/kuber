import 'package:kuber/features/category/domain/save_category_use_case.dart';
import 'package:kuber/features/transaction/domain/delete_transaction_use_case.dart';
import 'package:kuber/features/budget/domain/get_active_budgets_use_case.dart';
import 'package:kuber/features/budget/domain/ensure_budget_periods_use_case.dart';
import 'package:kuber/features/transaction/domain/balance_delta.dart';
import 'package:drift/drift.dart' show Table, TableInfo;
import 'package:kuber/core/money/money.dart';
import 'package:kuber/product/db/mappers.dart';
import 'package:kuber/features/transaction/domain/create_transactions_use_case.dart';
import 'package:kuber/features/transaction/domain/update_transaction_use_case.dart';
import 'package:kuber/features/budget/domain/save_budget_categories_use_case.dart';
import 'package:kuber/features/budget/domain/apply_month_cycle_use_case.dart';
import 'package:kuber/features/budget/domain/save_budget_use_case.dart';
import 'package:kuber/features/budget/domain/budget_period.dart';
import 'package:kuber/features/budget/domain/budget_details.dart';
import 'package:kuber/features/budget/data/drift_budget_repository.dart';
import 'package:kuber/features/transaction/data/drift_transaction_repository.dart';
import 'package:kuber/product/db/schema/transaction.schema.dart';
import 'package:kuber/product/db/schema/category.schema.dart';
import 'package:kuber/product/db/schema/userBudget.schema.dart';
import 'package:kuber/product/db/schema/budget.schema.dart';
import 'package:kuber/product/db/schema/account.schema.dart';
import 'package:kuber/features/account/data/drift_account_repository.dart';
import 'package:kuber/core/cache/local_manager.dart';
import 'package:kuber/features/category/data/drift_category_repository.dart';
import 'package:kuber/features/session/data/drift_user_repository.dart';
import 'package:kuber/features/session/data/prefs_session_repository.dart';
import 'package:kuber/features/profile/data/prefs_settings_repository.dart';
import 'package:kuber/product/db/app_database.dart';
import 'package:kuber/product/db/schema/user.schema.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'test_database.dart';

/// An amount in whole rupees.
Money rs(int rupees) => Money.rupees(rupees);

/// Real repositories over a throwaway database with one signed-in user.
class Fixture {
  Fixture._(this.db, this.userId);

  static Future<Fixture> create() async {
    SharedPreferences.setMockInitialValues({});
    await LocalManager.preferencesInit();
    final db = openTestDatabase();
    final id = await DriftUserRepository(db).save(
      User()
        ..deviceId = 'device-1'
        ..email = 'fixture@example.com',
    );
    await PrefsSessionRepository(
      LocalManager.instance,
    ).start(userId: id, suid: 'suid-1');
    return Fixture._(db, id);
  }

  final AppDatabase db;
  final String userId;
  final session = PrefsSessionRepository(LocalManager.instance);
  late final users = DriftUserRepository(db);
  late final categories = DriftCategoryRepository(db);
  late final accounts = DriftAccountRepository(db);
  late final budgets = DriftBudgetRepository(db);
  late final transactions = DriftTransactionRepository(db);
  late final settings = PrefsSettingsRepository(LocalManager.instance);
  late final saveBudget = SaveBudgetUseCase(
    budgets: budgets,
    session: session,
    settings: settings,
    runInTransaction: db.transaction,
  );
  late final ensurePeriods = EnsureBudgetPeriodsUseCase(
    budgets: budgets,
    settings: settings,
    runInTransaction: db.transaction,
  );
  late final applyMonthCycle = ApplyMonthCycleUseCase(
    settings: settings,
    budgets: budgets,
    session: session,
    runInTransaction: db.transaction,
  );
  late final activeBudgets = GetActiveBudgetsUseCase(
    budgets: budgets,
    transactions: transactions,
    ensurePeriods: ensurePeriods,
    session: session,
  );
  late final saveCategories = SaveBudgetCategoriesUseCase(
    budgets: budgets,
    session: session,
    runInTransaction: db.transaction,
  );

  late final createTransactions = CreateTransactionsUseCase(
    transactions: transactions,
    accounts: accounts,
    ensurePeriods: ensurePeriods,
    session: session,
    runInTransaction: db.transaction,
  );
  late final updateTransaction = UpdateTransactionUseCase(
    transactions: transactions,
    accounts: accounts,
    ensurePeriods: ensurePeriods,
    runInTransaction: db.transaction,
  );

  late final deleteTransaction = DeleteTransactionUseCase(
    transactions: transactions,
    accounts: accounts,
    runInTransaction: db.transaction,
  );

  late final saveCategory = SaveCategoryUseCase(
    categories: categories,
    transactions: transactions,
    accounts: accounts,
    session: session,
    runInTransaction: db.transaction,
  );

  /// A date safely inside the current monthly budget.
  final midMonth = DateTime(DateTime.now().year, DateTime.now().month, 15);

  Future<Account> addAccount({int balance = 1000}) async {
    final account =
        Account()
          ..name = 'Cash'
          ..balance = rs(balance);
    await accounts.save(account, userId: userId);
    return account;
  }

  Future<Category> addCategory({
    String name = 'Rent',
    CategoryType type = CategoryType.debit,
  }) async {
    final category =
        Category()
          ..name = name
          ..type = type;
    await categories.save(category, userId: userId);
    return category;
  }

  Future<Transaction> addRawTransaction(
    Category category,
    int amount, {
    DateTime? at,
  }) async {
    final tx =
        Transaction()
          ..amount = rs(amount)
          ..createdAt = at ?? midMonth
          ..userId = userId
          ..category = category
          ..transactionType = transactionTypeFor(category.type);
    await db.into(db.transactions).insert(tx.toRow());
    return tx;
  }

  Future<Account> account(String id) async =>
      (await accounts.getAll(userId)).firstWhere((a) => a.id == id);

  Future<Category> category(String id) async =>
      (await categories.getAll(userId)).firstWhere((c) => c.id == id);

  Future<int> count(TableInfo<Table, dynamic> table) async =>
      (await db.select(table).get()).length;

  /// Creates a monthly budget for the current month tracking [tracked].
  Future<BudgetDetails> addBudget({
    int planned = 1000,
    List<Category> tracked = const [],
  }) async {
    final template =
        Budget()
          ..title = 'Monthly'
          ..planned = rs(planned)
          ..period = 'monthly';
    final templateId = await budgets.saveTemplate(template, userId: userId);
    final range = budgetPeriodRange('monthly', midMonth)!;
    final id = await budgets.savePeriodBudget(
      UserBudget()
        ..planned = rs(planned)
        ..startDate = range.start
        ..endDate = range.end,
      templateId: templateId,
      userId: userId,
    );
    for (final c in tracked) {
      await budgets.saveCategory(
        id,
        CategoryBudgetData(categoryData: c, budget: rs(planned)),
        userId: userId,
      );
    }
    return activeBudget();
  }

  Future<BudgetDetails> activeBudget() async =>
      (await activeBudgets(midMonth)).single;
}
