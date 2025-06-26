import 'package:isar/isar.dart';
import 'package:kuber/product/db/db.dart';
import 'package:kuber/product/db/schema/transaction.schema.dart';
import 'package:kuber/product/db/schema/user.schema.dart';

import '../../product/db/schema/budget.schema.dart';
import '../../product/db/schema/category.schema.dart';
import '../../product/db/schema/categoryBudget.schema.dart';
import '../../product/db/schema/userBudget.schema.dart';

class BudgetService {
  BudgetService._();

  static final instance = BudgetService._();

  // 1. Get all Budgets by userId
  Future<List<Budget>> getAllBudgets(int userId) async {
    final budgets =
        await db.budget.filter().user((q) => q.idEqualTo(userId)).findAll();
    return budgets;
  }

  // 2. Get all UserBudgets by userId
  // FIXME: Date between logic need to change
  Future<List<BudgetDetails>> getAllUserBudgets(
    DateTime? dateTime,
    int userId,
  ) async {
    var now = (dateTime ?? DateTime.now());
    now = DateTime(now.year, now.month, now.day);

    var budgetRows =
        await db.userBudget
            .filter()
            .user((q) => q.idEqualTo(userId))
            .startDateLessThan(now, include: true)
            .endDateGreaterThan(now, include: true)
            .findAll();

    var budgetRows_ = await Future.wait(
      budgetRows.map((userBudget) async {
        final budget = userBudget.budget.value;

        return BudgetDetails(userBudget: userBudget, budget: budget);
      }),
    );

    // Then get all category budgets for these budgets
    final List<BudgetDetails> results = [];

    for (final budgetRow in budgetRows_) {
      final categoryBudgets =
          await db.categoryBudget
              .filter()
              .userBudget((q) => q.idEqualTo(budgetRow.userBudget.id))
              .findAll();

      final categoryBudgets_ = await Future.wait(
        categoryBudgets.map((cb) async {
          final category = cb.category.value;
          return CategoryWiseBudget(categoryBudget: cb, category: category!);
        }),
      );

      results.add(
        BudgetDetails(
          userBudget: budgetRow.userBudget,
          budget: budgetRow.budget,
          categoryBudget: categoryBudgets_,
        ),
      );
    }
    return results;
  }

  // 3. Get all CategoryBudgets by userId
  Future<List<CategoryBudget>> getAllCategoryBudgets(int userId) {
    return db.categoryBudget
        .filter()
        .user((q) => q.idEqualTo(userId))
        .findAll();
  }

  // 4. Update UserBudgets and CategoryBudgets when a transaction is made
  Future<void> updateBudgetsOnTransaction(int transactionId) async {
    // final txn = await (db.select(db.transactions)..where((t) => t.id.equals(transactionId))).getSingleOrNull();

    Transaction? transaction = await db.transaction.get(transactionId);

    final txn = transaction;

    if (txn == null) return;

    final userId = txn.user.value?.id ?? 1;
    final amount = txn.amount;
    final txnDate = txn.createdAt;
    final categoryId = txn.category.value;

    // Find all user budgets active for the txn date
    final existingUserBudgets =
        await db.userBudget
            .filter()
            .user((q) => q.idEqualTo(userId))
            // .startDateGreaterThan(txnDate)
            // .endDateLessThan(txnDate)
            .startDateLessThan(txnDate, include: true)
            .endDateGreaterThan(txnDate, include: true)
            .findAll();

    if (existingUserBudgets.isEmpty) {
      // No UserBudgets, check if template Budgets exist
      final templates =
          await db.budget.filter().user((q) => q.idEqualTo(userId)).findAll();

      if (templates.isEmpty) return; // No templates, leave

      // Create UserBudgets for each Budget template
      for (final template in templates) {
        final period = template.period;
        final now = txnDate;

        DateTime startDate;
        DateTime endDate;

        switch (period) {
          case "daily":
            startDate = DateTime(now.year, now.month, now.day);
            endDate = startDate;
            break;
          case "weekly":
            final weekday = now.weekday; // Monday = 1
            startDate = now.subtract(Duration(days: weekday - 1));
            endDate = startDate.add(const Duration(days: 6));
            break;
          case "monthly":
            startDate = DateTime(now.year, now.month, 1);
            endDate = DateTime(now.year, now.month + 1, 0);
            break;
          case "yearly":
            startDate = DateTime(now.year, 1, 1);
            endDate = DateTime(now.year, 12, 31);
            break;
          default:
            continue; // Unknown period, skip
        }

        final userBudget =
            UserBudget()
              ..user.value = await db.user.get(userId)
              ..budget.value = template
              ..planned = template.planned
              ..startDate = startDate
              ..endDate = endDate;

        await db.isar.writeTxn(() async {
          await db.isar.userBudgets.put(userBudget);
          await userBudget.user.save();
          await userBudget.budget.save();
        });

        final userBudgetId = userBudget.id;

        final categoryTemplates =
            await db.categoryBudget
                .filter()
                .user((u) => u.idEqualTo(userId))
                .userBudgetIsNull()
                .findAll();

        for (final catTemplate in categoryTemplates) {
          final newCatBudget =
              CategoryBudget()
                ..user.value = await db.user.get(userId)
                ..category.value = await db.category.get(
                  catTemplate.category.value?.id ?? 0,
                )
                ..userBudget.value = await db.userBudget.get(userBudgetId)
                ..planned = catTemplate.planned;

          await db.isar.writeTxn(() async {
            await db.categoryBudget.put(newCatBudget);
            await newCatBudget.user.save();
            await newCatBudget.category.save();
            await newCatBudget.userBudget.save();
          });
        }
      }
    }

    // Refresh UserBudgets
    final updatedUserBudgets = await getAllUserBudgets(txnDate, userId);

    for (final bd in updatedUserBudgets) {
      // Update UserBudget spent
      var cbd = bd.categoryBudget ?? [];

      for (var cb in cbd) {
        if (txn.category.value?.id == cb.category.id) {
          await db.isar.writeTxn(() async {
            final userBudget = await db.userBudget.get(bd.userBudget.id);
            if (userBudget != null) {
              userBudget.spent += amount;
              await db.isar.writeTxn(() async {
                await db.userBudget.put(userBudget);
                await userBudget.user.save();
                await userBudget.budget.save();
              });
            }
          });
        }
      }

      // If transaction has category, update CategoryBudget
      if (categoryId != null) {
        await db.isar.writeTxn(() async {
          final catBudget =
              await db.categoryBudget
                  .filter()
                  .user((u) => u.idEqualTo(userId))
                  .category((u) => u.idEqualTo(categoryId.id))
                  .userBudget((u) => u.idEqualTo(bd.userBudget.id))
                  .findFirst();

          if (catBudget != null) {
            catBudget.spent += amount;

            await db.isar.writeTxn(() async {
              await db.isar.categoryBudgets.put(catBudget);
            });
          }
        });
      }
    }
  }

  Future<void> setupUserBudgets(int budgetId) async {
    // Fetch the Budget
    final budget = await db.budget.filter().idEqualTo(budgetId).findFirst();

    if (budget == null) return;

    final userId = budget.user.value?.id ?? 1;
    final period = budget.period;

    var now = DateTime.now();
    now = DateTime(now.year, now.month, now.day);

    DateTime startDate;
    DateTime endDate;

    switch (period) {
      case "daily":
        startDate = DateTime(now.year, now.month, now.day);
        endDate = startDate;
        break;
      case "weekly":
        final weekday = now.weekday;
        startDate = now.subtract(Duration(days: weekday - 1));
        endDate = startDate.add(const Duration(days: 6));
        break;
      case "monthly":
        startDate = DateTime(now.year, now.month, 1);
        endDate = DateTime(now.year, now.month + 1, 0);
        break;
      case "yearly":
        startDate = DateTime(now.year, 1, 1);
        endDate = DateTime(now.year, 12, 31);
        break;
      default:
        return; // Unknown period
    }

    // Check if UserBudget already exists
    final existingUserBudget =
        await db.userBudget
            .filter()
            .user((u) => u.idEqualTo(userId))
            .budget((u) => u.idEqualTo(budgetId))
            .startDateEqualTo(startDate)
            .endDateEqualTo(endDate)
            .findFirst();

    //
    final transactions =
        await db.transaction
            .filter()
            .createdAtGreaterThan(startDate)
            .createdAtLessThan(endDate)
            .findAll();

    double spentSofar = 0.0;

    for (var tx in transactions) {
      if ((tx.category.value?.type == CategoryType.debit) ||
          (tx.category.value?.type == CategoryType.debt)) {
        spentSofar += tx.amount;
      }
    }

    int userBudgetId;

    if (existingUserBudget != null) {
      await db.isar.writeTxn(() async {
        final existingUserBudget_ =
            await db.userBudget
                .filter()
                .idEqualTo(existingUserBudget.id)
                .findFirst();

        if (existingUserBudget_ != null) {
          existingUserBudget_.planned = budget.planned;
          existingUserBudget_.spent = spentSofar;

          await db.isar.writeTxn(() async {
            await db.userBudget.put(existingUserBudget_);
          });
        }
      });

      userBudgetId = existingUserBudget.id;
    } else {
      // Insert new UserBudget
      userBudgetId = await db.isar.writeTxn(() async {
        var newBudget =
            UserBudget()
              ..user.value = await db.user.get(userId)
              ..budget.value = await db.budget.get(budgetId)
              ..planned = budget.planned
              ..spent = spentSofar
              ..startDate = startDate
              ..endDate = endDate;

        var newBudgetId = await db.userBudget.put(newBudget);

        await newBudget.user.save();
        await newBudget.budget.save();

        return newBudgetId;
      });
    }

    // TODO: Userbudget not null need to test
    final categoryTemplates =
        await db.categoryBudget
            .filter()
            .userBudget((q) => q.userIsNull())
            .user((q) => q.idEqualTo(userId))
            .findAll();

    for (final catTemplate in categoryTemplates) {
      // Check if category budget already exists for this userBudget
      var existingCatBudget =
          await db.categoryBudget
              .filter()
              .userBudget((q) => q.idEqualTo(userBudgetId))
              .category((q) => q.idEqualTo(catTemplate.category.value!.id))
              .findFirst();

      if (existingCatBudget != null) {
        // Update existing
        await db.isar.writeTxn(() async {
          final existingCatBudget2 = await db.categoryBudget.get(
            existingCatBudget.id,
          );
          if (existingCatBudget2 != null) {
            existingCatBudget.planned = catTemplate.planned;

            await db.isar.writeTxn(() async {
              await db.categoryBudget.put(existingCatBudget);
            });
          }
        });
      } else {
        // Insert new
        await db.isar.writeTxn(() async {
          final newCategoryBudget =
              CategoryBudget()
                ..user.value = await db.user.get(userId)
                ..category.value = await db.category.get(
                  catTemplate.category.value!.id,
                )
                ..userBudget.value = await db.userBudget.get(userBudgetId)
                ..planned = catTemplate.planned;

          await db.isar.writeTxn(() async {
            await db.categoryBudget.put(newCategoryBudget);
            await newCategoryBudget.user.save();
            await newCategoryBudget.category.save();
            await newCategoryBudget.userBudget.save();
          });
        });
      }
    }
  }

  Future updateUserBudget(Transaction oTx, int id) async {
    Transaction? transaction = await db.transaction.get(id);

    final txn = transaction;

    if (txn == null) return;

    final userId = txn.user.value?.id ?? 1;
    final amount = txn.amount;
    final txnDate = txn.createdAt;
    final categoryId = txn.category.value;

    // Refresh UserBudgets
    final updatedUserBudgets = await getAllUserBudgets(txnDate, userId);

    for (final bd in updatedUserBudgets) {
      // Update UserBudget spent
      var cbd = bd.categoryBudget ?? [];

      for (var cb in cbd) {
        if (txn.category.value?.id == cb.category.id) {
          await db.isar.writeTxn(() async {
            final userBudget = await db.userBudget.get(bd.userBudget.id);
            if (userBudget != null) {

              // Reducing the old one
              userBudget.spent -= oTx.amount;

              userBudget.spent += amount;

              await db.isar.writeTxn(() async {
                await db.userBudget.put(userBudget);
                await userBudget.user.save();
                await userBudget.budget.save();
              });
            }
          });
        }
      }

      // If transaction has category, update CategoryBudget
      if (categoryId != null) {
        await db.isar.writeTxn(() async {
          final catBudget =
              await db.categoryBudget
                  .filter()
                  .user((u) => u.idEqualTo(userId))
                  .category((u) => u.idEqualTo(categoryId.id))
                  .userBudget((u) => u.idEqualTo(bd.userBudget.id))
                  .findFirst();

          if (catBudget != null) {

            // Reducing the old one
            catBudget.spent -= oTx.amount;

            catBudget.spent += amount;

            await db.isar.writeTxn(() async {
              await db.isar.categoryBudgets.put(catBudget);
            });
          }
        });
      }
    }
  }
}

class BudgetDetails {
  final UserBudget userBudget;
  final Budget? budget;
  final List<CategoryWiseBudget>? categoryBudget;

  BudgetDetails({required this.userBudget, this.categoryBudget, this.budget});
}

class CategoryWiseBudget {
  final CategoryBudget categoryBudget;
  final Category category;

  CategoryWiseBudget({required this.categoryBudget, required this.category});
}
