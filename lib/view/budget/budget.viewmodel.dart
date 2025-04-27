import 'package:drift/drift.dart';
import 'package:flutter/material.dart';
import 'package:kuber/core/base/base_model.dart';
import 'package:kuber/core/enums/pref.dart';
import 'package:kuber/product/db/db.dart';
import 'package:toastification/toastification.dart';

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

  List<PeriodItem> periodList = [
    PeriodItem(icon: '🌳', name: 'Yearly', value: 'yearly'),
    PeriodItem(icon: '🌷', name: 'Monthly', value: 'monthly'),
    PeriodItem(icon: '🍃', name: 'Weekly', value: 'weekly'),
    PeriodItem(icon: '🌱', name: 'Daily', value: 'daily'),
  ];

  //endregion
  @override
  void init() {
    uid = int.parse(localManager.getString(Pref.uid));
  }

  Future getBudget() async {
    setState(ViewState.busy);

    budgetList = await BudgetService.instance.getAllUserBudgets(uid);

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
              period: Value(formVal["period"]),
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
}

class PeriodItem {
  final String icon;
  final String name;
  final String value;

  const PeriodItem({
    required this.icon,
    required this.name,
    required this.value,
  });
}
