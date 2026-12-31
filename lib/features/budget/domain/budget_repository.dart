import 'package:kuber/product/db/schema/budget.schema.dart';
import 'package:kuber/product/db/schema/userBudget.schema.dart';
import 'package:kuber/features/budget/domain/budget_details.dart';

abstract interface class BudgetRepository {
  Stream<List<Budget>> watchTemplates(String userId);

  /// Fires when category limits on any period budget change.
  Stream<void> watchCategoryLimits(String userId);
  Future<List<Budget>> getTemplates(String userId);
  Future<String> saveTemplate(Budget budget, {required String userId});

  /// Budgets active on [date], with their template and categories loaded.
  /// Spending is not filled in.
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

  /// Updates an existing limit, or adds a new one.
  Future<void> saveCategory(
    String userBudgetId,
    CategoryBudgetData data, {
    required String userId,
  });
  Future<void> removeCategory(String userBudgetId, String categoryId);
}
