import 'package:kuber/features/budget/domain/budget_details.dart';
import 'package:kuber/features/budget/domain/budget_repository.dart';
import 'package:kuber/features/budget/domain/budget_spending.dart';
import 'package:kuber/features/budget/domain/ensure_budget_periods_use_case.dart';
import 'package:kuber/features/session/domain/session_repository.dart';
import 'package:kuber/features/transaction/domain/transaction_repository.dart';

class GetActiveBudgetsUseCase {
  GetActiveBudgetsUseCase({
    required BudgetRepository budgets,
    required TransactionRepository transactions,
    required EnsureBudgetPeriodsUseCase ensurePeriods,
    required SessionRepository session,
  }) : _budgets = budgets,
       _transactions = transactions,
       _ensurePeriods = ensurePeriods,
       _session = session;

  final BudgetRepository _budgets;
  final TransactionRepository _transactions;
  final EnsureBudgetPeriodsUseCase _ensurePeriods;
  final SessionRepository _session;

  /// Budgets active on [date], with spending calculated from transactions.
  Future<List<BudgetDetails>> call(DateTime date, {DateTime? now}) async {
    final userId = _session.userId;
    await _ensurePeriods(date, userId: userId, now: now);
    final active = await _budgets.getActive(date, userId: userId);
    if (active.isEmpty) return active;

    final starts = [for (final d in active) d.userBudget.startDate]..sort();
    final ends = [for (final d in active) d.userBudget.endDate]..sort();
    final rows = await _transactions.getInDays(
      starts.first,
      ends.last,
      userId: userId,
    );
    for (final details in active) {
      fillSpending(details, rows);
    }
    return active;
  }
}
