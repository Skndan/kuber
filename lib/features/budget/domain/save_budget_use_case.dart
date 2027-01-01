import 'package:kuber/core/database/run_in_transaction.dart';
import 'package:kuber/product/db/schema/budget.schema.dart';
import 'package:kuber/product/db/schema/userBudget.schema.dart';
import 'package:kuber/features/session/domain/session_repository.dart';
import 'package:kuber/features/budget/domain/budget_repository.dart';
import 'package:kuber/features/budget/domain/budget_period.dart';
import 'package:kuber/features/profile/domain/settings_repository.dart';

class SaveBudgetUseCase {
  SaveBudgetUseCase({
    required BudgetRepository budgets,
    required SessionRepository session,
    required SettingsRepository settings,
    required RunInTransaction runInTransaction,
  }) : _budgets = budgets,
       _session = session,
       _settings = settings,
       _runInTransaction = runInTransaction;

  final BudgetRepository _budgets;
  final SessionRepository _session;
  final SettingsRepository _settings;
  final RunInTransaction _runInTransaction;

  /// Saves the template and creates or updates its budget for the current period.
  Future<void> call(Budget budget, {DateTime? now}) =>
      _runInTransaction(() async {
        final userId = _session.userId;
        // Read before saving: the form edits the same object in place.
        final oldPeriod =
            (await _budgets.getTemplates(
              userId,
            )).where((b) => b.id == budget.id).firstOrNull?.period;
        final templateId = await _budgets.saveTemplate(budget, userId: userId);
        final nowAt = now ?? DateTime.now();
        final range = budgetPeriodRange(
          budget.period,
          nowAt,
          monthStartDay: _settings.monthStartDay,
        );
        if (range == null) return;

        final active =
            (await _budgets.getActive(
              nowAt,
              userId: userId,
            )).where((d) => d.budget?.id == templateId).firstOrNull;
        final period =
            active?.userBudget ??
            await _budgets.findPeriodBudget(
              templateId,
              start: range.start,
              end: range.end,
            ) ??
            (UserBudget()
              ..startDate = range.start
              ..endDate = range.end);
        period.planned = budget.planned;
        // An unchanged period keeps its dates, as a new month start day can
        // have extended them.
        if (oldPeriod != null && oldPeriod != budget.period) {
          period
            ..startDate = range.start
            ..endDate = range.end;
        }
        await _budgets.savePeriodBudget(
          period,
          templateId: templateId,
          userId: userId,
        );
      });
}
