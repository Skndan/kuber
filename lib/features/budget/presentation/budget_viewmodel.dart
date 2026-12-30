import 'package:kuber/core/base/base_model.dart';
import 'package:kuber/core/command/command.dart';
import 'package:flutter/foundation.dart' show ValueNotifier;
import 'package:kuber/product/db/schema/budget.schema.dart';
import 'package:kuber/product/db/schema/category.schema.dart';
import 'package:kuber/features/session/domain/session_repository.dart';
import 'package:kuber/features/category/domain/category_repository.dart';
import 'package:kuber/features/budget/domain/budget_repository.dart';
import 'package:kuber/features/budget/domain/budget_details.dart';
import 'package:kuber/features/budget/domain/save_budget_use_case.dart';
import 'package:kuber/features/budget/domain/save_budget_categories_use_case.dart';
import 'package:kuber/features/budget/presentation/period_items.dart';

typedef BudgetInput = ({Budget? existing, Map<String, dynamic> form});

class BudgetViewModel extends BaseModel {
  BudgetViewModel({
    required BudgetRepository budgets,
    required CategoryRepository categories,
    required SessionRepository session,
    required SaveBudgetUseCase saveBudget,
    required SaveBudgetCategoriesUseCase saveCategories,
  }) {
    loadBudgets = bindCommand(
      Command1(
        (date) => guard(() async {
          budgetList = await budgets.getActive(
            date ?? DateTime.now(),
            userId: session.userId,
          );
          categoryList = await categories.getAll(session.userId);
        }),
      ),
    );
    save = bindCommand(
      Command1((input) => guard(() => saveBudget(_toBudget(input)))),
    );
    this.saveCategories = bindCommand(
      Command1(
        (details) =>
            guard(() => saveCategories(details, selectedCategories.value)),
      ),
    );
  }

  late final Command1<void, DateTime?> loadBudgets;
  late final Command1<void, BudgetInput> save;
  late final Command1<void, BudgetDetails> saveCategories;

  List<BudgetDetails> budgetList = [];
  List<Category> categoryList = [];
  final ValueNotifier<List<CategoryBudgetData>> selectedCategories =
      ValueNotifier([]);

  DateTime _selectedDateTime = DateTime.now();
  DateTime get selectedDateTime => _selectedDateTime;
  set selectedDateTime(DateTime value) {
    _selectedDateTime = value;
    notifyListeners();
  }

  Budget _toBudget(BudgetInput input) {
    final now = DateTime.now();
    final budget = input.existing ?? (Budget()..createdAt = now);
    if (input.existing != null) budget.updatedAt = now;
    return budget
      ..title = input.form["title"]
      ..planned = double.parse(input.form["planned"].toString())
      ..period = input.form["period"] ?? 'monthly';
  }

  PeriodItem getPeriod(Budget? budget) => periodList.firstWhere(
    (p) => p.value == (budget?.period ?? 'monthly'),
  );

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
    selectedCategories.dispose();
    super.dispose();
  }
}
