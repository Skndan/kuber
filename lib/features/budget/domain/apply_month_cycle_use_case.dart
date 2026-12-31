import 'package:kuber/core/database/run_in_transaction.dart';
import 'package:kuber/features/budget/domain/budget_period.dart';
import 'package:kuber/features/budget/domain/budget_repository.dart';
import 'package:kuber/features/profile/domain/settings_repository.dart';
import 'package:kuber/features/session/domain/session_repository.dart';

class ApplyMonthCycleUseCase {
  ApplyMonthCycleUseCase({
    required SettingsRepository settings,
    required BudgetRepository budgets,
    required SessionRepository session,
    required RunInTransaction runInTransaction,
  }) : _settings = settings,
       _budgets = budgets,
       _session = session,
       _runInTransaction = runInTransaction;

  final SettingsRepository _settings;
  final BudgetRepository _budgets;
  final SessionRepository _session;
  final RunInTransaction _runInTransaction;

  /// Saves [day] and extends each active monthly period so it still ends the
  /// day before the next cycle start.
  Future<void> call(int day, {DateTime? now}) => _runInTransaction(() async {
    final startDay = clampMonthStartDay(day);
    await _settings.setMonthStartDay(startDay);
    final today = now ?? DateTime.now();
    for (final details in await _budgets.getActive(
      today,
      userId: _session.userId,
    )) {
      if (details.budget?.period != 'monthly') continue;
      final period = details.userBudget;
      final nextStart = nextMonthCycleStart(period.endDate, startDay);
      final newEnd = DateTime(
        nextStart.year,
        nextStart.month,
        nextStart.day - 1,
      );
      if (!newEnd.isAfter(period.endDate)) continue;
      period.endDate = newEnd;
      await _budgets.savePeriodBudget(
        period,
        templateId: details.budget!.id,
        userId: _session.userId,
      );
    }
  });
}
