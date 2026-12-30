import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:isar/isar.dart';
import 'package:kuber/core/base/base_model.dart';
import 'package:kuber/core/command/command.dart';
import 'package:kuber/core/command/result.dart';
import 'package:kuber/core/enums/pref.dart';
import 'package:kuber/product/data/content.dart' show Content;
import 'package:kuber/product/db/db.dart';
import 'package:kuber/product/db/schema/budget.schema.dart';
import 'package:kuber/product/db/schema/category.schema.dart';
import 'package:kuber/product/db/schema/transaction.schema.dart';
import 'package:kuber/product/db/schema/user.schema.dart';
import 'package:kuber/product/db/schema/userBudget.schema.dart';
import 'package:kuber/view/budget/budget.service.dart';
import 'package:kuber/view/home/model/card.model.dart';
import 'package:toastification/toastification.dart';

/// Created by Balaji Malathi on 6/26/2025 at 11:24.
class CardViewModel extends BaseModel with BaseViewModel {
  CardViewModel() {
    loadCard = bindCommand(Command1(_loadCard));
  }

  late final Command1<void, String> loadCard;

  @override
  void setContext(BuildContext context) => this.context = context;

  //region Variable Initialization
  BudgetService budgetService = BudgetService.instance;
  final formKey = GlobalKey<FormBuilderState>();

  bool budgetAvailable = false;
  late CardContent cardContent;
  int uid = 0;

  String period = 'monthly', budgetPeriod = 'monthly';

  //endregion
  @override
  void init() {
    uid = localManager.getInt(Pref.uid);
  }

  Future<void> getCardDetails(String period) => loadCard.execute(period);

  Future<Result<void>> _loadCard(String period) async {
    cardContent = await Content().getCardContent();
    await analyzeUserBudget(period);
    return const Result.ok(null);
  }

  Future<void> analyzeUserBudget(String period) async {
    final currentBudget = await getCurrentBudget(period);
    if (currentBudget == null) {
      toastification.show(
        style: ToastificationStyle.simple,
        title: Text("❌ No budget found for $period"),
        autoCloseDuration: const Duration(seconds: 3),
      );
      budgetAvailable = false;
      notifyListeners();
      return;
    }

    final totalSpent_ = await getTotalSpentForBudget(currentBudget);
    final spentToday_ = await getSpentToday(currentBudget.startDate);
    final daysPassed =
        DateTime.now().difference(currentBudget.startDate).inDays + 1;
    final daysRemaining_ =
        currentBudget.endDate.difference(DateTime.now()).inDays + 1;

    planned = currentBudget.planned;
    remaining = (planned - totalSpent_);

    final dailyAvg_ = remaining / daysRemaining_;

    print("Current $period Budget: ₹${currentBudget.planned}");
    print("Total Spent: ₹$totalSpent_");
    print("Spent Today: ₹$spentToday_");
    print("planned: ₹$planned");
    print("End Date: ${currentBudget.endDate}");
    print("Days Remaining: $daysRemaining_");
    print("Remaining: $remaining");
    print("Daily Average Spend: ₹${dailyAvg_.toStringAsFixed(2)}");

    budgetPeriod = currentBudget.budget.value?.period ?? 'monthly';
    totalSpent = totalSpent_;
    spentToday = spentToday_;
    dailyAvg = dailyAvg_;

    budgetAvailable = true;
    notifyListeners();
  }

  double planned = 0.0,
      totalSpent = 0.0,
      spentToday = 0.0,
      dailyAvg = 0.0,
      remaining = 0.0;

  Future<UserBudget?> getCurrentBudget(String period) async {
    final now = DateTime.now();

    final budgets =
        await db.userBudget
            .filter()
            .user((q) => q.idEqualTo(uid))
            .budget((q) => q.periodEqualTo(period))
            .startDateLessThan(now)
            .endDateGreaterThan(now)
            .findAll();

    return budgets.isNotEmpty ? budgets.first : null;
  }

  Future<double> getSpentToday(DateTime budgetStart) async {
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);
    final endOfDay = startOfDay.add(Duration(days: 1));

    final transactions =
        await db.transaction
            .filter()
            .user((q) => q.idEqualTo(uid))
            .createdAtBetween(startOfDay, endOfDay)
            .category((q) => q.typeEqualTo(CategoryType.debit))
            .transactionTypeEqualTo("debit")
            .findAll();

    double total = 0.0;
    for (final tx in transactions) {
      total += tx.amount;
    }

    return total;
  }

  Future<double> getTotalSpentForBudget(UserBudget userBudget) async {
    // await userBudget.categoryBudgets.load(); // ensure links are loaded
    //
    // double totalSpent = 0.0;
    //
    // for (final cb in userBudget.categoryBudgets) {
    //   totalSpent += cb.spent;
    // }
    //
    // return totalSpent;
    //
    return userBudget.spent;
  }
}
