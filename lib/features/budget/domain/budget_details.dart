import 'package:kuber/core/money/money.dart';
import 'package:kuber/product/db/schema/budget.schema.dart';
import 'package:kuber/product/db/schema/userBudget.schema.dart';
import 'package:kuber/product/db/schema/categoryBudget.schema.dart';
import 'package:kuber/product/db/schema/category.schema.dart';

class BudgetDetails {
  final UserBudget userBudget;
  final Budget? budget;
  final List<CategoryWiseBudget>? categoryBudget;

  /// Debit and debt spend in the period that this budget does not track.
  /// Calculated when budgets are loaded. Never stored.
  Money untrackedSpent;

  BudgetDetails({
    required this.userBudget,
    this.categoryBudget,
    this.budget,
    this.untrackedSpent = Money.zero,
  });
}

class CategoryWiseBudget {
  final CategoryBudget categoryBudget;
  final Category category;

  CategoryWiseBudget({required this.categoryBudget, required this.category});
}

class CategoryBudgetData {
  final Category categoryData;
  final Money budget;

  const CategoryBudgetData({required this.categoryData, required this.budget});
}

extension CategoryBudgetListX on List<CategoryBudgetData> {
  void updateBudgetForCategory({
    required Category category,
    required Money newBudget,
  }) {
    final index = indexWhere((cbd) => cbd.categoryData.id == category.id);
    if (index != -1) {
      this[index] = CategoryBudgetData(
        categoryData: category,
        budget: newBudget,
      );
    }
  }
}
