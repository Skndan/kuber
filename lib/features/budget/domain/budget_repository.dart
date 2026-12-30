import 'package:kuber/core/money/money.dart';
import 'package:kuber/product/db/schema/budget.schema.dart';
import 'package:kuber/product/db/schema/userBudget.schema.dart';
import 'package:kuber/features/budget/domain/budget_details.dart';

abstract interface class BudgetRepository {
  Stream<List<Budget>> watchTemplates(String userId);
  Future<List<Budget>> getTemplates(String userId);
  Future<String> saveTemplate(Budget budget, {required String userId});

  /// Budgets active on [date], with their template and categories loaded.
  Future<List<BudgetDetails>> getActive(
    DateTime date, {
    required String userId,
  });
  Future<UserBudget?> findPeriodBudget(
    String budgetId, {
    required DateTime start,
    required DateTime end,
  });

  /// The category limits of [templateId]'s latest period ending before [before].
  Future<List<CategoryWiseBudget>> previousCategories(
    String templateId, {
    required DateTime before,
  });
  Future<String> savePeriodBudget(
    UserBudget budget, {
    required String templateId,
    required String userId,
  });

  /// Adds [amount] to the budget and its category limit, if the category is tracked.
  Future<void> addSpend({
    required String userBudgetId,
    required String categoryId,
    required Money amount,
  });
  Future<void> setSpent(String userBudgetId, Money spent);

  /// Updates an existing limit, or adds a new one and counts [spent] toward the budget.
  Future<void> saveCategory(
    String userBudgetId,
    CategoryBudgetData data, {
    required Money spent,
    required String userId,
  });
  Future<void> removeCategory(String userBudgetId, String categoryId);
}
