import 'package:drift/drift.dart';
import 'package:flutter/material.dart';
import 'package:kuber/core/base/base_model.dart';
import 'package:kuber/core/enums/pref.dart';
import 'package:kuber/product/db/db.dart';
import 'package:toastification/toastification.dart';

import 'budget.model.dart';
import 'budget.service.dart';

/// Created by Balaji Malathi on 4/26/2025 at 21:12.
class BudgetViewModel extends BaseModel with BaseViewModel {
  @override
  void setContext(BuildContext context) => this.context = context;

  //region Variable Initialization

  int uid = 0;

  String _accountError = '';

  String get accountError => _accountError;

  set accountError(String value) {
    _accountError = value;
    notifyListeners();
  }

  // String _period = 'monthly';
  //
  // String get period => _period;
  //
  // set period(String value) {
  //   _period = value;
  //   notifyListeners();
  // }

  List<BudgetDetails> budgetList = [];

  List<CategoryData> categoryList = [];

  List<CategoryBudgetData> categoryBudgetDataList = [];

  ValueNotifier<List<CategoryBudgetData>> selectedCategories = ValueNotifier(
    [],
  );

  DateTime _selectedDateTime = DateTime.now();

  DateTime get selectedDateTime => _selectedDateTime;

  set selectedDateTime(DateTime value) {
    _selectedDateTime = value;
    notifyListeners();
  }

  //endregion
  @override
  void init() {
    uid = int.parse(localManager.getString(Pref.uid));
  }

  Future getBudget(DateTime? datetime) async {
    setState(ViewState.busy);

    budgetList.clear();

    budgetList = await BudgetService.instance.getAllUserBudgets(datetime, uid);

    categoryList = await db.categoryDao.getAllCategory(uid);

    setState(ViewState.idle);
  }

  Future submit(Budget? budget, Map<String, dynamic> formVal) async {
    var budgetId = 0;

    if (budget != null) {
      budgetId = budget.id;
      // Update
      await (db.update(db.budgets)..where((b) => b.id.equals(budget.id)))
          .write(
            BudgetsCompanion(
              title: Value(formVal["title"]),
              planned: Value(double.parse(formVal["planned"].toString())),
              period: Value(formVal["period"]),
            ),
          )
          .then((s) {
            toastification.show(
              style: ToastificationStyle.simple,
              title: Text("✅ Budget Updated"),
              autoCloseDuration: const Duration(seconds: 3),
              icon: null,
            );
          });
    } else {
      // Create
      await db
          .into(db.budgets)
          .insert(
            BudgetsCompanion.insert(
              userId: Value(uid),
              title: formVal["title"],
              planned: double.parse(formVal["planned"].toString()),
              period: Value(formVal["period"] ?? 'monthly'),
            ),
          )
          .then((s) {
            budgetId = s;
            toastification.show(
              style: ToastificationStyle.simple,
              title: Text("✅ New Budget Added"),
              autoCloseDuration: const Duration(seconds: 3),
              icon: null,
            );
          });
    }

    await BudgetService.instance.setupUserBudgets(budgetId).then((s) {
      Navigator.of(context).pop();
    });
  }

  PeriodItem getPeriod(Budget? budget) {
    if (budget == null) {
      return periodList.firstWhere((p) => p.value == 'monthly');
    }

    return periodList.firstWhere((p) => p.value == budget.period);
  }

  Future saveSelectedCategories(BudgetDetails budget) async {
    var ub = budget.userBudget;

    List<CategoryBudgetData> selectedCategories = this.selectedCategories.value;

    List<CategoryBudget> existingCatBudgets =
        await (db.select(db.categoryBudgets)
          ..where((cb) => cb.userBudgetId.equals(ub.id))).get();

    await db.transaction(() async {
      // Delete Categories
      for (var existing in existingCatBudgets) {
        final stillSelected = selectedCategories.any(
          (cat) => cat.categoryData.id == existing.categoryId,
        );

        if (!stillSelected) {
          await (db.delete(db.categoryBudgets)
            ..where((cb) => cb.id.equals(existing.id))).go();

          // reduce the userbudget spent value
          await (db.update(db.userBudgets)
            ..where((cb) => cb.id.equals(ub.id))).write(
            UserBudgetsCompanion(spent: Value(ub.spent - existing.spent)),
          );

          return;
        }
      }

      for (final catTemplate in selectedCategories) {
        CategoryData cbd = catTemplate.categoryData;

        // Check if category budget already exists for this userBudget
        final existingCatBudget =
            await (db.select(db.categoryBudgets)
                  ..where((cb) => cb.userBudgetId.equals(ub.id))
                  ..where((cb) => cb.categoryId.equals(cbd.id)))
                .getSingleOrNull();

        if (existingCatBudget != null) {
          // Update existing
          await (db.update(db.categoryBudgets)
            ..where((cb) => cb.id.equals(existingCatBudget.id))).write(
            CategoryBudgetsCompanion(planned: Value(catTemplate.budget)),
          );
        } else {
          double spent = 0.0;

          // Get all the transaction by category this month
          var tc =
              await (db.select(db.transactions)
                    ..where((cb) => cb.category.equals(cbd.id))
                ..where((cb) => cb.createdAt.isSmallerOrEqualValue(ub.endDate))
                ..where((cb) => cb.createdAt.isBiggerOrEqualValue(ub.startDate))
              )
                  .get();

          for (var t in tc) {
            spent += t.amount;
          }

          // Update user budget
          await (db.update(db.userBudgets)..where(
            (cb) => cb.id.equals(ub.id),
          )).write(UserBudgetsCompanion(spent: Value(ub.spent + spent)));

          // Insert new
          await db
              .into(db.categoryBudgets)
              .insert(
                CategoryBudgetsCompanion.insert(
                  userId: Value(uid),
                  categoryId: Value(cbd.id),
                  userBudgetId: Value(ub.id),
                  spent: Value(spent),
                  planned: Value(catTemplate.budget),
                ),
              );
        }
      }
    });
  }

  Future getCategoryWiseBudget(List<CategoryWiseBudget> list) async {
    List<CategoryBudgetData> catBudget = [];

    for (var item in list) {
      catBudget.add(
        CategoryBudgetData(
          categoryData: item.category,
          budget: item.categoryBudget.planned,
        ),
      );
    }

    selectedCategories.value = catBudget;
  }
}

class CategoryBudgetData {
  final CategoryData categoryData;
  final double budget;

  const CategoryBudgetData({required this.categoryData, required this.budget});
}

extension CategoryBudgetListX on List<CategoryBudgetData> {
  void updateBudgetForCategory({
    required CategoryData category,
    required double newBudget,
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
