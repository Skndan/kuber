import 'package:kuber/features/transaction/domain/create_transactions_use_case.dart';
import 'package:kuber/features/transaction/domain/update_transaction_use_case.dart';
import 'package:kuber/features/budget/domain/save_budget_categories_use_case.dart';
import 'package:kuber/features/budget/domain/apply_transaction_to_budgets_use_case.dart';
import 'package:kuber/features/budget/domain/save_budget_use_case.dart';
import 'package:kuber/features/budget/domain/budget_period.dart';
import 'package:kuber/features/budget/domain/budget_details.dart';
import 'package:kuber/features/budget/data/isar_budget_repository.dart';
import 'package:kuber/features/transaction/data/isar_transaction_repository.dart';
import 'package:kuber/product/db/schema/transaction.schema.dart';
import 'package:kuber/product/db/schema/category.schema.dart';
import 'package:kuber/product/db/schema/userBudget.schema.dart';
import 'package:kuber/product/db/schema/budget.schema.dart';
import 'package:kuber/product/db/schema/account.schema.dart';
import 'package:kuber/features/account/data/isar_account_repository.dart';
import 'package:kuber/core/cache/local_manager.dart';
import 'package:kuber/features/category/data/isar_category_repository.dart';
import 'package:kuber/features/session/data/isar_user_repository.dart';
import 'package:kuber/features/session/data/prefs_session_repository.dart';
import 'package:kuber/product/db/db.dart';
import 'package:kuber/product/db/schema/user.schema.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'test_database.dart';

/// Real repositories over a throwaway database with one signed-in user.
class Fixture {
  Fixture._(this.db, this.userId);

  static Future<Fixture> create() async {
    SharedPreferences.setMockInitialValues({});
    await LocalManager.preferencesInit();
    final db = await openTestDatabase();
    final id = await IsarUserRepository(db).save(
      User()
        ..deviceId = 'device-1'
        ..email = 'fixture@example.com',
    );
    await PrefsSessionRepository(
      LocalManager.instance,
    ).start(userId: id, suid: 'suid-1');
    return Fixture._(db, id);
  }

  final DatabaseService db;
  final int userId;
  final session = PrefsSessionRepository(LocalManager.instance);
  late final users = IsarUserRepository(db);
  late final categories = IsarCategoryRepository(db);
  late final accounts = IsarAccountRepository(db);
  late final budgets = IsarBudgetRepository(db);
  late final transactions = IsarTransactionRepository(db);
  late final saveBudget = SaveBudgetUseCase(
    budgets: budgets,
    transactions: transactions,
    session: session,
    runInTransaction: db.write,
  );
  late final applyToBudgets = ApplyTransactionToBudgetsUseCase(
    budgets: budgets,
    runInTransaction: db.write,
  );
  late final saveCategories = SaveBudgetCategoriesUseCase(
    budgets: budgets,
    transactions: transactions,
    session: session,
    runInTransaction: db.write,
  );

  late final createTransactions = CreateTransactionsUseCase(transactions: transactions, accounts: accounts, applyToBudgets: applyToBudgets, session: session, runInTransaction: db.write,);
  late final updateTransaction = UpdateTransactionUseCase(transactions: transactions, accounts: accounts, applyToBudgets: applyToBudgets, session: session, runInTransaction: db.write,);

  /// A date safely inside the current monthly budget.
  final midMonth = DateTime(DateTime.now().year, DateTime.now().month, 15);

  Future<Account> addAccount({double balance = 1000}) async {
    final account =
        Account()
          ..name = 'Cash'
          ..balance = balance;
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
    double amount, {
    DateTime? at,
  }) async {
    final tx =
        Transaction()
          ..amount = amount
          ..createdAt = at ?? midMonth
          ..user.value = await users.get(userId)
          ..category.value = category;
    await db.write(() async {
      await db.transaction.put(tx);
      await tx.user.save();
      await tx.category.save();
    });
    return tx;
  }

  /// Creates a monthly budget for the current month tracking [tracked].
  Future<BudgetDetails> addBudget({
    double planned = 1000,
    List<Category> tracked = const [],
  }) async {
    final template =
        Budget()
          ..title = 'Monthly'
          ..planned = planned
          ..period = 'monthly';
    final templateId = await budgets.saveTemplate(template, userId: userId);
    final range = budgetPeriodRange('monthly', midMonth)!;
    final id = await budgets.savePeriodBudget(
      UserBudget()
        ..planned = planned
        ..startDate = range.start
        ..endDate = range.end,
      templateId: templateId,
      userId: userId,
    );
    for (final c in tracked) {
      await budgets.saveCategory(
        id,
        CategoryBudgetData(categoryData: c, budget: planned),
        spent: 0,
        userId: userId,
      );
    }
    return activeBudget();
  }

  Future<BudgetDetails> activeBudget() async =>
      (await budgets.getActive(midMonth, userId: userId)).single;
}
