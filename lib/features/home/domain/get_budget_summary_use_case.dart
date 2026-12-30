import 'package:kuber/core/money/money.dart';
import 'package:kuber/product/db/schema/category.schema.dart';
import 'package:kuber/features/session/domain/session_repository.dart';
import 'package:kuber/features/budget/domain/budget_repository.dart';
import 'package:kuber/features/budget/domain/budget_period.dart';
import 'package:kuber/features/transaction/domain/transaction_repository.dart';

class BudgetSummary {
  const BudgetSummary({
    required this.planned,
    required this.remaining,
    required this.spentToday,
    required this.dailyAverage,
  });

  final Money planned;
  final Money remaining;
  final Money spentToday;
  final Money dailyAverage;
}

class GetBudgetSummaryUseCase {
  GetBudgetSummaryUseCase({
    required BudgetRepository budgets,
    required TransactionRepository transactions,
    required SessionRepository session,
  }) : _budgets = budgets,
       _transactions = transactions,
       _session = session;

  final BudgetRepository _budgets;
  final TransactionRepository _transactions;
  final SessionRepository _session;

  /// Summarizes the active budget for [period], or returns null if none.
  Future<BudgetSummary?> call(String period, {DateTime? now}) async {
    final at = now ?? DateTime.now();
    final userId = _session.userId;
    final active = await _budgets.getActive(at, userId: userId);
    final budget =
        active.where((d) => d.budget?.period == period).firstOrNull?.userBudget;
    if (budget == null) return null;

    final today = startOfDay(at);
    final rows = await _transactions.getBetween(
      // getBetween excludes its bounds, and picked dates fall on midnight.
      today.subtract(const Duration(microseconds: 1)),
      DateTime(today.year, today.month, today.day + 1),
      userId: userId,
    );
    var spentToday = Money.zero;
    for (final tx in rows) {
      if (tx.category?.type == CategoryType.debit &&
          tx.transactionType == 'debit') {
        spentToday += tx.amount;
      }
    }

    final remaining = budget.planned - budget.spent;
    final daysRemaining = budget.endDate.difference(at).inDays + 1;
    return BudgetSummary(
      planned: budget.planned,
      remaining: remaining,
      spentToday: spentToday,
      dailyAverage: remaining ~/ daysRemaining,
    );
  }
}
