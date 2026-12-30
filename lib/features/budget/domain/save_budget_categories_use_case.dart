import 'package:kuber/core/money/money.dart';
import 'package:kuber/product/db/schema/transaction.schema.dart';
import 'package:kuber/core/database/run_in_transaction.dart';
import 'package:kuber/features/session/domain/session_repository.dart';
import 'package:kuber/features/transaction/domain/transaction_repository.dart';
import 'package:kuber/features/budget/domain/budget_repository.dart';
import 'package:kuber/features/budget/domain/budget_details.dart';

class SaveBudgetCategoriesUseCase {
  SaveBudgetCategoriesUseCase({
    required BudgetRepository budgets,
    required TransactionRepository transactions,
    required SessionRepository session,
    required RunInTransaction runInTransaction,
  }) : _budgets = budgets,
       _transactions = transactions,
       _session = session,
       _runInTransaction = runInTransaction;

  final BudgetRepository _budgets;
  final TransactionRepository _transactions;
  final SessionRepository _session;
  final RunInTransaction _runInTransaction;

  Future<void> call(BudgetDetails details, List<CategoryBudgetData> selected) =>
      _runInTransaction(() async {
        final userId = _session.userId;
        final budget = details.userBudget;
        final existing = {
          for (final c in details.categoryBudget ?? <CategoryWiseBudget>[])
            c.category.id,
        };
        final wanted = {for (final c in selected) c.categoryData.id};

        for (final id in existing.difference(wanted)) {
          await _budgets.removeCategory(budget.id, id);
        }

        final rows =
            wanted.difference(existing).isEmpty
                ? const <Transaction>[]
                : await _transactions.getBetween(
                  budget.startDate,
                  budget.endDate,
                  userId: userId,
                );
        for (final data in selected) {
          var spent = Money.zero;
          for (final tx in rows) {
            if (tx.category?.id == data.categoryData.id) {
              spent += tx.amount;
            }
          }
          await _budgets.saveCategory(
            budget.id,
            data,
            spent: spent,
            userId: userId,
          );
        }
      });
}
