import 'package:kuber/core/database/run_in_transaction.dart';
import 'package:kuber/product/db/schema/budget.schema.dart';
import 'package:kuber/product/db/schema/userBudget.schema.dart';
import 'package:kuber/features/session/domain/session_repository.dart';
import 'package:kuber/features/budget/domain/budget_repository.dart';
import 'package:kuber/features/budget/domain/budget_period.dart';

class SaveBudgetUseCase {
  SaveBudgetUseCase({
    required BudgetRepository budgets,
    required SessionRepository session,
    required RunInTransaction runInTransaction,
  }) : _budgets = budgets,
       _session = session,
       _runInTransaction = runInTransaction;

  final BudgetRepository _budgets;
  final SessionRepository _session;
  final RunInTransaction _runInTransaction;

  /// Saves the template and creates or updates its budget for the current period.
  Future<void> call(Budget budget, {DateTime? now}) =>
      _runInTransaction(() async {
        final userId = _session.userId;
        final templateId = await _budgets.saveTemplate(budget, userId: userId);
        final range = budgetPeriodRange(budget.period, now ?? DateTime.now());
        if (range == null) return;

        final period =
            await _budgets.findPeriodBudget(
              templateId,
              start: range.start,
              end: range.end,
            ) ??
            (UserBudget()
              ..startDate = range.start
              ..endDate = range.end);
        period.planned = budget.planned;
        await _budgets.savePeriodBudget(
          period,
          templateId: templateId,
          userId: userId,
        );
      });
}
