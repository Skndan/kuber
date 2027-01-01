import 'package:kuber/core/money/money.dart';
import 'package:kuber/features/budget/domain/budget_details.dart';
import 'package:kuber/features/budget/domain/get_active_budgets_use_case.dart';
import 'package:kuber/features/profile/domain/settings_repository.dart';

abstract interface class BudgetAlertNotifier {
  Future<void> show({required String title, required String body});
}

abstract interface class BudgetAlertLog {
  Set<String> get sent;
  Future<void> replace(Set<String> keys);
}

/// Sends a notification the first time a budget or category limit crosses
/// its alert level. Later expenses stay quiet until spending drops back under.
class CheckBudgetAlertsUseCase {
  CheckBudgetAlertsUseCase({
    required SettingsRepository settings,
    required GetActiveBudgetsUseCase activeBudgets,
    required BudgetAlertNotifier alerts,
    required BudgetAlertLog log,
    DateTime Function()? now,
  }) : _settings = settings,
       _activeBudgets = activeBudgets,
       _alerts = alerts,
       _log = log,
       _now = now ?? DateTime.now;

  final SettingsRepository _settings;
  final GetActiveBudgetsUseCase _activeBudgets;
  final BudgetAlertNotifier _alerts;
  final BudgetAlertLog _log;
  final DateTime Function() _now;

  Future<void> call() async {
    if (!_settings.budgetAlert) {
      await _log.replace({});
      return;
    }

    final over = <String, ({String title, String body})>{};
    for (final details in await _activeBudgets(_now())) {
      over.addAll(_crossed(details));
    }

    final previous = _log.sent;
    for (final entry in over.entries) {
      if (previous.contains(entry.key)) continue;
      await _alerts.show(title: entry.value.title, body: entry.value.body);
    }
    await _log.replace(over.keys.toSet());
  }

  Map<String, ({String title, String body})> _crossed(BudgetDetails details) {
    final budget = details.budget;
    if (budget == null) return {};
    final alert = budget.alert / 100;
    final period = details.userBudget.startDate.toIso8601String();
    final found = <String, ({String title, String body})>{};

    void consider({
      required String key,
      required String name,
      required Money spent,
      required Money planned,
      required String kind,
    }) {
      if (!(planned > Money.zero) || spent.ratioOf(planned) < alert) return;
      final percent = (spent.ratioOf(planned) * 100).round();
      found[key] = (
        title: '$name is at $percent% of its $kind',
        body: '${_rupees(spent)} of ${_rupees(planned)} spent',
      );
    }

    consider(
      key: 'b:${budget.id}:$period',
      name: budget.title.isEmpty ? 'Budget' : budget.title,
      spent: details.userBudget.spent,
      planned: details.userBudget.planned,
      kind: 'budget',
    );

    for (final item in details.categoryBudget ?? const <CategoryWiseBudget>[]) {
      consider(
        key: 'c:${budget.id}:${item.category.id}:$period',
        name: item.category.name,
        spent: item.categoryBudget.spent,
        planned: item.categoryBudget.planned,
        kind: 'limit',
      );
    }
    return found;
  }
}

String _rupees(Money amount) => '₹${(amount.paise / 100).round()}';
