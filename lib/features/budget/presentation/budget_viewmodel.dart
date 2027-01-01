import 'dart:async';

import 'package:kuber/features/budget/domain/get_active_budgets_use_case.dart';
import 'package:kuber/core/money/money.dart';
import 'package:kuber/core/base/base_model.dart';
import 'package:kuber/core/command/command.dart';
import 'package:flutter/foundation.dart' show ValueNotifier;
import 'package:kuber/product/db/schema/budget.schema.dart';
import 'package:kuber/product/db/schema/category.schema.dart';
import 'package:kuber/features/session/domain/session_repository.dart';
import 'package:kuber/features/category/domain/category_repository.dart';
import 'package:kuber/features/transaction/domain/transaction_repository.dart';
import 'package:kuber/features/budget/domain/budget_details.dart';
import 'package:kuber/features/budget/domain/save_budget_use_case.dart';
import 'package:kuber/features/budget/domain/save_budget_categories_use_case.dart';
import 'package:kuber/features/budget/presentation/period_items.dart';
import 'package:kuber/features/budget/domain/budget_period.dart';
import 'package:kuber/product/analytics/analytics_event.dart';
import 'package:kuber/product/analytics/analytics_service.dart';

typedef BudgetInput = ({Budget? existing, Map<String, dynamic> form});

class BudgetViewModel extends BaseModel {
  BudgetViewModel({
    required GetActiveBudgetsUseCase activeBudgets,
    required CategoryRepository categories,
    required SessionRepository session,
    TransactionRepository? transactions,
    required SaveBudgetUseCase saveBudget,
    required SaveBudgetCategoriesUseCase saveCategories,
    int Function()? monthStartDay,
    DateTime Function()? now,
    AnalyticsService? analytics,
  }) : _analytics = analytics,
       _saveBudget = saveBudget,
       _activeBudgets = activeBudgets,
       _categories = categories,
       _session = session,
       _transactions = transactions,
       _monthStartDay = monthStartDay ?? (() => 1),
       _now = now ?? DateTime.now {
    loadBudgets = bindCommand(Command1((date) => guard(() => _load(date))));
    save = bindCommand(Command1((input) => guard(() => _save(input))));
    this.saveCategories = bindCommand(
      Command1(
        (details) =>
            guard(() => saveCategories(details, selectedCategories.value)),
      ),
    );
  }

  final GetActiveBudgetsUseCase _activeBudgets;
  final CategoryRepository _categories;
  final SessionRepository _session;
  final TransactionRepository? _transactions;
  final SaveBudgetUseCase _saveBudget;
  final AnalyticsService? _analytics;
  StreamSubscription<Object?>? _watching;
  bool _disposed = false;

  late final Command1<void, DateTime?> loadBudgets;
  late final Command1<void, BudgetInput> save;
  late final Command1<void, BudgetDetails> saveCategories;

  List<BudgetDetails> budgetList = [];
  List<Category> categoryList = [];
  final ValueNotifier<List<CategoryBudgetData>> selectedCategories =
      ValueNotifier([]);

  final int Function() _monthStartDay;
  final DateTime Function() _now;
  int get monthStartDay => _monthStartDay();

  DateTime _selectedDateTime = DateTime.now();
  DateTime get selectedDateTime => _selectedDateTime;
  set selectedDateTime(DateTime value) {
    _selectedDateTime = value;
    notifyListeners();
  }

  Future<void> _load(DateTime? date) async {
    _watching ??= _transactions
        ?.watchRecent(_session.userId, limit: 1)
        .skip(1)
        .listen((_) => _refresh());
    final selected = date ?? _selectedDateTime;
    final now = _now();
    final startDay = _monthStartDay();
    final selectedRange = budgetPeriodRange(
      'monthly',
      selected,
      monthStartDay: startDay,
    );
    final currentRange = budgetPeriodRange(
      'monthly',
      now,
      monthStartDay: startDay,
    );
    // The cycle picker gives the cycle start, which would hide this week's budgets.
    budgetList = await _activeBudgets(
      selectedRange == currentRange ? now : selected,
      now: now,
    );
    categoryList = [
      for (final c in await _categories.getAll(_session.userId))
        if (c.type != CategoryType.credit) c,
    ];
  }

  /// Updates the list in place, without the loading spinner.
  Future<void> _refresh() async {
    try {
      await _load(null);
    } on Exception {
      return;
    }
    if (!_disposed) notifyListeners();
  }

  Future<void> _save(BudgetInput input) async {
    final budget = _toBudget(input);
    await _saveBudget(budget);
    if (input.existing != null) return;
    await _analytics?.track(AnalyticsEvent.budgetCreated, {
      'period': budget.period,
      'source': 'form',
    });
  }

  Budget _toBudget(BudgetInput input) {
    final budget = input.existing ?? Budget();
    // The slider runs from 0 to 1. It stays null until it is moved.
    final alert = input.form['alert'] as double?;
    return budget
      ..title = input.form["title"]
      ..planned = Money.parse(input.form["planned"].toString())
      ..period = input.form["period"] ?? 'monthly'
      ..alert = alert == null ? budget.alert : (alert * 100).round();
  }

  PeriodItem getPeriod(Budget? budget) =>
      periodList.firstWhere((p) => p.value == (budget?.period ?? 'monthly'));

  void selectCategories(List<CategoryWiseBudget> list) {
    selectedCategories.value = [
      for (final item in list)
        CategoryBudgetData(
          categoryData: item.category,
          budget: item.categoryBudget.planned,
        ),
    ];
  }

  @override
  void dispose() {
    _disposed = true;
    _watching?.cancel();
    selectedCategories.dispose();
    super.dispose();
  }
}
