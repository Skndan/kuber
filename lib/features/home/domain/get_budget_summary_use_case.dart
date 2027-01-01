import 'package:kuber/features/budget/domain/budget_spending.dart';
import 'package:kuber/features/budget/domain/get_active_budgets_use_case.dart';
import 'package:kuber/core/money/money.dart';
import 'package:kuber/features/session/domain/session_repository.dart';
import 'package:kuber/features/budget/domain/budget_period.dart';
import 'package:kuber/features/transaction/domain/transaction_repository.dart';

class BudgetSummary {
  const BudgetSummary({
    required this.planned,
    required this.remaining,
    required this.spentToday,
    required this.spentTodayTracked,
    required this.untrackedToday,
    required this.dailyAverage,
  });

  final Money planned;
  final Money remaining;
  final Money spentToday;
  final Money spentTodayTracked;
  final Money untrackedToday;
  final Money dailyAverage;
}

class GetBudgetSummaryUseCase {
  GetBudgetSummaryUseCase({
    required GetActiveBudgetsUseCase activeBudgets,
    required TransactionRepository transactions,
    required SessionRepository session,
  }) : _activeBudgets = activeBudgets,
       _transactions = transactions,
       _session = session;

  final GetActiveBudgetsUseCase _activeBudgets;
  final TransactionRepository _transactions;
  final SessionRepository _session;

  /// Summarizes the active budget for [period], or returns null if none.
  Future<BudgetSummary?> call(String period, {DateTime? now}) async {
    final at = now ?? DateTime.now();
    final userId = _session.userId;
    final active = await _activeBudgets(at, now: at);
    final details = active.where((d) => d.budget?.period == period).firstOrNull;
    if (details == null) return null;
    final budget = details.userBudget;

    final today = startOfDay(at);
    final rows = await _transactions.getInDays(today, today, userId: userId);
    var spentToday = Money.zero;
    var spentTodayTracked = Money.zero;
    for (final tx in rows) {
      if (!isSpend(tx)) continue;
      spentToday += spendAmount(tx);
      if (countsToward(details, tx)) spentTodayTracked += spendAmount(tx);
    }

    final remaining = budget.planned - budget.spent;
    final daysInPeriod = daysLeft(budget.startDate, budget.endDate);
    return BudgetSummary(
      planned: budget.planned,
      remaining: remaining,
      spentToday: spentToday,
      spentTodayTracked: spentTodayTracked,
      untrackedToday: spentToday - spentTodayTracked,
      dailyAverage: remaining ~/ daysInPeriod,
    );
  }
}
