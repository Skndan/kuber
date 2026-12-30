import 'package:kuber/core/money/money.dart';
import 'package:kuber/core/database/run_in_transaction.dart';
import 'package:kuber/product/db/schema/userBudget.schema.dart';
import 'package:kuber/features/budget/domain/budget_repository.dart';
import 'package:kuber/features/budget/domain/budget_period.dart';

class ApplyTransactionToBudgetsUseCase {
  ApplyTransactionToBudgetsUseCase({
    required BudgetRepository budgets,
    required RunInTransaction runInTransaction,
  }) : _budgets = budgets,
       _runInTransaction = runInTransaction;

  final BudgetRepository _budgets;
  final RunInTransaction _runInTransaction;

  /// Counts [amount] toward every active budget that tracks [categoryId].
  /// Pass a negative [amount] to reverse an earlier transaction.
  Future<void> call({
    required String userId,
    required String categoryId,
    required Money amount,
    required DateTime date,
  }) => _runInTransaction(() async {
    var active = await _budgets.getActive(date, userId: userId);
    if (active.isEmpty && amount > Money.zero) {
      for (final template in await _budgets.getTemplates(userId)) {
        final range = budgetPeriodRange(template.period, date);
        if (range == null) continue;
        await _budgets.savePeriodBudget(
          UserBudget()
            ..planned = template.planned
            ..startDate = range.start
            ..endDate = range.end,
          templateId: template.id,
          userId: userId,
        );
      }
      active = await _budgets.getActive(date, userId: userId);
    }

    for (final details in active) {
      await _budgets.addSpend(
        userBudgetId: details.userBudget.id,
        categoryId: categoryId,
        amount: amount,
      );
    }
  });
}
