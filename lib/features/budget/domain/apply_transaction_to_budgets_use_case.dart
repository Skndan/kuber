import 'package:kuber/core/money/money.dart';
import 'package:kuber/core/database/run_in_transaction.dart';
import 'package:kuber/features/budget/domain/budget_repository.dart';
import 'package:kuber/features/budget/domain/ensure_budget_periods_use_case.dart';

class ApplyTransactionToBudgetsUseCase {
  ApplyTransactionToBudgetsUseCase({
    required BudgetRepository budgets,
    required EnsureBudgetPeriodsUseCase ensurePeriods,
    required RunInTransaction runInTransaction,
  }) : _budgets = budgets,
       _ensurePeriods = ensurePeriods,
       _runInTransaction = runInTransaction;

  final BudgetRepository _budgets;
  final EnsureBudgetPeriodsUseCase _ensurePeriods;
  final RunInTransaction _runInTransaction;

  /// Counts [amount] toward every active budget that tracks [categoryId].
  /// Pass a negative [amount] to reverse an earlier transaction.
  Future<void> call({
    required String userId,
    required String categoryId,
    required Money amount,
    required DateTime date,
  }) => _runInTransaction(() async {
    if (amount > Money.zero) await _ensurePeriods(date, userId: userId);
    for (final details in await _budgets.getActive(date, userId: userId)) {
      await _budgets.addSpend(
        userBudgetId: details.userBudget.id,
        categoryId: categoryId,
        amount: amount,
      );
    }
  });
}
