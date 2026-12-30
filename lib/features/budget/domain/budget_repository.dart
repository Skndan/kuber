import 'package:kuber/product/db/schema/budget.schema.dart';
import 'package:kuber/product/db/schema/userBudget.schema.dart';
import 'package:kuber/features/budget/domain/budget_details.dart';

abstract interface class BudgetRepository {
  Stream<List<Budget>> watchTemplates(int userId);
  Future<List<Budget>> getTemplates(int userId);
  Future<int> saveTemplate(Budget budget, {required int userId});

  /// Budgets active on [date], with their template and categories loaded.
  Future<List<BudgetDetails>> getActive(DateTime date, {required int userId});
  Future<UserBudget?> findPeriodBudget(
    int budgetId, {
    required DateTime start,
    required DateTime end,
  });
  Future<int> savePeriodBudget(
    UserBudget budget, {
    required int templateId,
    required int userId,
  });

  /// Adds [amount] to the budget and its category limit, if the category is tracked.
  Future<void> addSpend({
    required int userBudgetId,
    required int categoryId,
    required double amount,
  });
  Future<void> setSpent(int userBudgetId, double spent);

  /// Updates an existing limit, or adds a new one and counts [spent] toward the budget.
  Future<void> saveCategory(
    int userBudgetId,
    CategoryBudgetData data, {
    required double spent,
    required int userId,
  });
  Future<void> removeCategory(int userBudgetId, int categoryId);
}
