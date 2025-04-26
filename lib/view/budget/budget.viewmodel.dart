import 'package:flutter/material.dart';
import 'package:kuber/core/base/base_model.dart';
import 'package:kuber/core/enums/pref.dart';
import 'package:kuber/product/db/db.dart';

import 'budget.service.dart';

/// Created by Balaji Malathi on 4/26/2025 at 21:12.
class BudgetViewModel extends BaseModel with BaseViewModel {
  @override
  void setContext(BuildContext context) => this.context = context;

  //region Variable Initialization

  int uid = 0;

  Budget? budget;

  //endregion
  @override
  void init() {
    uid = int.parse(localManager.getString(Pref.uid));
  }

  Future getBudget() async {
    setState(ViewState.busy);

    budget = await BudgetCalculationService(db).initializeBudgetsIfNeeded(uid);

    setState(ViewState.idle);
  }
}
