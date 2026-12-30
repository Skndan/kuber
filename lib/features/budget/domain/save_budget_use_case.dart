import 'package:kuber/core/money/money.dart';
import 'package:kuber/core/database/run_in_transaction.dart';
import 'package:kuber/product/db/schema/budget.schema.dart';
import 'package:kuber/product/db/schema/userBudget.schema.dart';
import 'package:kuber/product/db/schema/category.schema.dart';
import 'package:kuber/features/session/domain/session_repository.dart';
import 'package:kuber/features/transaction/domain/transaction_repository.dart';
import 'package:kuber/features/budget/domain/budget_repository.dart';
import 'package:kuber/features/budget/domain/budget_period.dart';

class SaveBudgetUseCase {
  SaveBudgetUseCase({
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

  /// Saves the template and creates or updates its budget for the current period.
  Future<void> call(Budget budget, {DateTime? now}) =>
      _runInTransaction(() async {
        final userId = _session.userId;
        final templateId = await _budgets.saveTemplate(budget, userId: userId);
        final range = budgetPeriodRange(budget.period, now ?? DateTime.now());
        if (range == null) return;

        final rows = await _transactions.getBetween(
          range.start,
          range.end,
          userId: userId,
        );
        var spent = Money.zero;
        for (final tx in rows) {
          final type = tx.category?.type;
          if (type == CategoryType.debit || type == CategoryType.debt) {
            spent += tx.amount;
          }
        }

        final period =
            await _budgets.findPeriodBudget(
              templateId,
              start: range.start,
              end: range.end,
            ) ??
            (UserBudget()
              ..startDate = range.start
              ..endDate = range.end);
        period
          ..planned = budget.planned
          ..spent = spent;
        await _budgets.savePeriodBudget(
          period,
          templateId: templateId,
          userId: userId,
        );
      });
}
