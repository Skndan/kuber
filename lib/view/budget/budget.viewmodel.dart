import 'package:flutter/material.dart';
import 'package:isar/isar.dart';
import 'package:kuber/core/base/base_model.dart';
import 'package:kuber/core/enums/pref.dart';
import 'package:kuber/product/db/db.dart';
import 'package:kuber/product/db/schema/transaction.schema.dart';
import 'package:kuber/product/db/schema/user.schema.dart';
import 'package:kuber/product/db/schema/userBudget.schema.dart';
import 'package:toastification/toastification.dart';

import '../../product/db/schema/budget.schema.dart';
import '../../product/db/schema/category.schema.dart';
import '../../product/db/schema/categoryBudget.schema.dart';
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

  List<Category> categoryList = [];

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

    categoryList =
        await db.category
            .filter()
            .user(
              (q) => q.idEqualTo(uid),
            ) // Assuming `id` is the field in `User`
            .findAll();

    setState(ViewState.idle);
  }

  Future submit(Budget? budget, Map<String, dynamic> formVal) async {
    var budgetId = 0;

    if (budget != null) {
      budgetId = budget.id;
      // Update
      await db.isar
          .writeTxn(() async {
            await db.budget.put(
              Budget()
                ..id =
                    budget
                        .id // Update the existing budget's ID
                ..title = formVal["title"]
                ..planned = double.parse(formVal["planned"].toString())
                ..period = formVal["period"]
                ..user.value = await db.user.get(
                  uid,
                ) // Assuming you are linking user
                ..updatedAt =
                    DateTime.now(), // Assuming you're setting updatedAt here
            );
          })
          .then((_) {
            toastification.show(
              style: ToastificationStyle.simple,
              title: Text("✅ Budget Updated"),
              autoCloseDuration: const Duration(seconds: 3),
              icon: null,
            );
          });
    } else {
      // Create
      await db.isar
          .writeTxn(() async {
            budgetId = await db.budget.put(
              Budget()
                ..title = formVal["title"]
                ..planned = double.parse(formVal["planned"].toString())
                ..period = formVal["period"] ?? 'monthly'
                ..user.value = await db.user.get(
                  uid,
                ) // Assuming you are linking user
                ..createdAt = DateTime.now(),
            );
          })
          .then((_) {
            toastification.show(
              style: ToastificationStyle.simple,
              title: Text("✅ New Budget Added"),
              autoCloseDuration: const Duration(seconds: 3),
              icon: null,
            );
          });
    }

    // Assuming setupUserBudgets works the same way
    await BudgetService.instance.setupUserBudgets(budgetId).then((_) {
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
        await db.categoryBudget
            .filter()
            .userBudget((q) => q.idEqualTo(ub.id))
            .findAll();

    await db.isar.writeTxn(() async {
      // Delete Categories
      for (var existing in existingCatBudgets) {
        final stillSelected = selectedCategories.any(
          (cat) => cat.categoryData.id == existing.category.value?.id,
        );

        if (!stillSelected) {
          await db.categoryBudget.filter().idEqualTo(existing.id).deleteFirst();

          // reduce the userbudget spent value
          await db.userBudget.put(
            UserBudget()
              ..id = ub.id
              ..spent = ub.spent - existing.spent,
          );

          return;
        }
      }

      for (final catTemplate in selectedCategories) {
        Category cbd = catTemplate.categoryData;

        // Check if category budget already exists for this userBudget
        final existingCatBudget =
            await db.categoryBudget
                .filter()
                .userBudget((q) => q.idEqualTo(ub.id))
                .category((q) => q.idEqualTo(cbd.id))
                .findFirst();

        if (existingCatBudget != null) {
          // Update existing
          await db.isar.writeTxn(() async {
            final existingCatBudget =
                await db.categoryBudget
                    .filter()
                    .userBudget((q) => q.idEqualTo(ub.id))
                    .category((q) => q.idEqualTo(cbd.id))
                    .findFirst();

            if (existingCatBudget != null) {
              // Update the existing category budget with new planned value
              existingCatBudget.planned = catTemplate.budget;
              await db.categoryBudget.put(existingCatBudget);
            }
          });
        } else {
          double spent = 0.0;

          // Get all the transaction by category this month
          var tc =
              await db.transaction
                  .filter()
                  .category((q) => q.idEqualTo(cbd.id))
                  .createdAtGreaterThan(ub.startDate)
                  .createdAtLessThan(ub.endDate)
                  .findAll();

          for (var t in tc) {
            spent += t.amount;
          }

          // Update user budget
          await db.userBudget.put(
            UserBudget()
              ..id =
                  ub
                      .id // Ensure you're updating the correct entry by setting the id
              ..spent = ub.spent + spent,
          );

          // Insert new
          await db.categoryBudget.put(
            CategoryBudget()
              ..user.value = await db.user.get(uid)
              ..category.value = await db.category.get(cbd.id)
              ..userBudget.value = await db.userBudget.get(ub.id)
              ..spent = spent
              ..planned = catTemplate.budget,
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
  final Category categoryData;
  final double budget;

  const CategoryBudgetData({required this.categoryData, required this.budget});
}

extension CategoryBudgetListX on List<CategoryBudgetData> {
  void updateBudgetForCategory({
    required Category category,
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
