import 'package:kuber/core/database/run_in_transaction.dart';
import 'package:kuber/features/session/domain/session_repository.dart';
import 'package:kuber/features/budget/domain/budget_repository.dart';
import 'package:kuber/features/budget/domain/budget_details.dart';

class SaveBudgetCategoriesUseCase {
  SaveBudgetCategoriesUseCase({
    required BudgetRepository budgets,
    required SessionRepository session,
    required RunInTransaction runInTransaction,
  }) : _budgets = budgets,
       _session = session,
       _runInTransaction = runInTransaction;

  final BudgetRepository _budgets;
  final SessionRepository _session;
  final RunInTransaction _runInTransaction;

  Future<void> call(BudgetDetails details, List<CategoryBudgetData> selected) =>
      _runInTransaction(() async {
        final userId = _session.userId;
        final budgetId = details.userBudget.id;
        final existing = {
          for (final c in details.categoryBudget ?? <CategoryWiseBudget>[])
            c.category.id,
        };
        final wanted = {for (final c in selected) c.categoryData.id};

        for (final id in existing.difference(wanted)) {
          await _budgets.removeCategory(budgetId, id);
        }
        for (final data in selected) {
          await _budgets.saveCategory(budgetId, data, userId: userId);
        }
      });
}
