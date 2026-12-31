import 'package:kuber/core/database/run_in_transaction.dart';
import 'package:kuber/features/budget/domain/budget_details.dart';
import 'package:kuber/features/budget/domain/budget_repository.dart';
import 'package:kuber/features/budget/domain/budget_period.dart';
import 'package:kuber/product/db/schema/userBudget.schema.dart';
import 'package:kuber/features/profile/domain/settings_repository.dart';

class EnsureBudgetPeriodsUseCase {
  EnsureBudgetPeriodsUseCase({
    required BudgetRepository budgets,
    required SettingsRepository settings,
    required RunInTransaction runInTransaction,
  }) : _budgets = budgets,
       _settings = settings,
       _runInTransaction = runInTransaction;

  final BudgetRepository _budgets;
  final SettingsRepository _settings;
  final RunInTransaction _runInTransaction;

  /// Gives every template without a budget on [date] one for that period,
  /// copying the category limits of its previous period.
  /// Only periods that contain [now] are created.
  Future<void> call(DateTime date, {required String userId, DateTime? now}) =>
      _runInTransaction(() async {
        final today = now ?? DateTime.now();
        final covered = {
          for (final d in await _budgets.getActive(date, userId: userId))
            d.budget?.id,
        };
        for (final template in await _budgets.getTemplates(userId)) {
          if (covered.contains(template.id)) continue;
          final startDay = _settings.monthStartDay;
          final range = budgetPeriodRange(
            template.period,
            date,
            monthStartDay: startDay,
          );
          if (range == null ||
              range !=
                  budgetPeriodRange(
                    template.period,
                    today,
                    monthStartDay: startDay,
                  )) {
            continue;
          }
          final carried = await _budgets.previousCategories(
            template.id,
            before: range.start,
          );
          final id = await _budgets.savePeriodBudget(
            UserBudget()
              ..planned = template.planned
              ..startDate = range.start
              ..endDate = range.end,
            templateId: template.id,
            userId: userId,
          );
          for (final c in carried) {
            await _budgets.saveCategory(
              id,
              CategoryBudgetData(
                categoryData: c.category,
                budget: c.categoryBudget.planned,
              ),
              userId: userId,
            );
          }
        }
      });
}
