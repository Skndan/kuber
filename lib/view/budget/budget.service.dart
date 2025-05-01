import 'package:isar/isar.dart';
import 'package:kuber/product/db/db.dart';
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
  Future<List<BudgetDetails>> getAllUserBudgets(
    DateTime? dateTime,
    int userId,
  ) async {
    final now = dateTime ?? DateTime.now();

    final budgetRows =
        await (db.select(db.userBudgets).join([
                innerJoin(
                  db.budgets,
                  db.budgets.id.equalsExp(db.userBudgets.budgetId),
                ),
              ])
              ..where(db.userBudgets.userId.equals(userId))
              ..where(db.userBudgets.startDate.isSmallerOrEqualValue(now))
              ..where(db.userBudgets.endDate.isBiggerOrEqualValue(now)))
            .map((row) {
              return BudgetDetails(
                userBudget: row.readTable(db.userBudgets),
                budget: row.readTable(db.budgets),
              );
            })
            .get();

    // Then get all category budgets for these budgets
    final List<BudgetDetails> results = [];

    for (final budgetRow in budgetRows) {
      final categoryBudgets =
          await (db.select(db.categoryBudget).join([
            innerJoin(
              db.category,
              db.category.id.equalsExp(db.categoryBudget.categoryId),
            ),
          ])..where(
            db.categoryBudget.userBudgetId.equals(budgetRow.userBudget.id),
          )).map((row) {
            return CategoryWiseBudget(
              categoryBudget: row.readTable(db.categoryBudget),
              category: row.readTable(db.category),
            );
          }).get();

      results.add(
        BudgetDetails(
          userBudget: budgetRow.userBudget,
          budget: budgetRow.budget,
          categoryBudget: categoryBudgets,
        ),
      );
    }
    return results;
  }

  // 3. Get all CategoryBudgets by userId
  Future<List<CategoryBudget>> getAllCategoryBudgets(int userId) {
    return (db.select(db.categoryBudgets)
      ..where((tbl) => tbl.userId.equals(userId))).get();
  }

  // 4. Update UserBudgets and CategoryBudgets when a transaction is made
  Future<void> updateBudgetsOnTransaction(int transactionId) async {
    // final txn = await (db.select(db.transactions)..where((t) => t.id.equals(transactionId))).getSingleOrNull();

    TransactionWithDetails? transactionDetails = await db.transactionDao
        .getTransactionById(transactionId);

    final txn = transactionDetails?.transaction;

    if (txn == null) return;

    final userId = txn.userId ?? 1;
    final amount = txn.amount;
    final txnDate = txn.createdAt;
    final categoryId = txn.category;

    // Find all user budgets active for the txn date
    final existingUserBudgets =
        await (db.select(db.userBudgets)
              ..where((b) => b.userId.equals(userId))
              ..where((b) => b.startDate.isSmallerOrEqualValue(txnDate))
              ..where((b) => b.endDate.isBiggerOrEqualValue(txnDate)))
            .get();

    if (existingUserBudgets.isEmpty) {
      // No UserBudgets, check if template Budgets exist
      final templates =
          await (db.select(db.budgets)
            ..where((b) => b.userId.equals(userId))).get();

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

        final userBudgetId = await db
            .into(db.userBudgets)
            .insert(
              UserBudgetsCompanion.insert(
                userId: Value(userId),
                budgetId: Value(template.id),
                planned: template.planned,
                startDate: startDate,
                endDate: endDate,
              ),
            );

        // Copy CategoryBudgets if any exist
        final categoryTemplates =
            await (db.select(db.categoryBudgets)
              ..where((c) => c.userId.equals(userId))).get();

        for (final catTemplate in categoryTemplates) {
          await db
              .into(db.categoryBudgets)
              .insert(
                CategoryBudgetsCompanion.insert(
                  userId: Value(userId),
                  categoryId: Value(catTemplate.categoryId),
                  userBudgetId: Value(userBudgetId),
                  planned: Value(catTemplate.planned),
                ),
              );
        }
      }
    }

    // Refresh UserBudgets
    final updatedUserBudgets = await getAllUserBudgets(txnDate, userId);

    for (final bd in updatedUserBudgets) {
      // Update UserBudget spent
      var cbd = bd.categoryBudget ?? [];

      for (var cb in cbd) {
        if (txn.category == cb.category.id) {
          await (db.update(db.userBudgets)
            ..where((b) => b.id.equals(bd.userBudget.id))).write(
            UserBudgetsCompanion(spent: Value(bd.userBudget.spent + amount)),
          );
        }
      }

      // If transaction has category, update CategoryBudget
      if (categoryId != null) {
        final catBudget =
            await (db.select(db.categoryBudgets)
                  ..where((c) => c.userId.equals(userId))
                  ..where((c) => c.categoryId.equals(categoryId))
                  ..where((c) => c.userBudgetId.equals(bd.userBudget.id)))
                .getSingleOrNull();

        if (catBudget != null) {
          await (db.update(db.categoryBudgets)
            ..where((c) => c.id.equals(catBudget.id))).write(
            CategoryBudgetsCompanion(spent: Value(catBudget.spent + amount)),
          );
        }
      }
    }
  }

  Future<void> setupUserBudgets(int budgetId) async {
    // Fetch the Budget
    final budget =
        await (db.select(db.budgets)
          ..where((b) => b.id.equals(budgetId))).getSingleOrNull();
    if (budget == null) return;

    final userId = budget.userId ?? 1;
    final period = budget.period;
    final now = DateTime.now();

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
        await (db.select(db.userBudgets)
              ..where((ub) => ub.userId.equals(userId))
              ..where((ub) => ub.budgetId.equals(budgetId))
              ..where((ub) => ub.startDate.equals(startDate))
              ..where((ub) => ub.endDate.equals(endDate)))
            .getSingleOrNull();

    //
    final transactions =
        await (db.select(db.transactions)..where(
          (t) =>
              t.createdAt.isBiggerOrEqualValue(startDate) &
              t.createdAt.isSmallerOrEqualValue(endDate),
        )).get();

    double spentSofar = 0.0;

    for (var tx in transactions) {
      spentSofar += tx.amount;
    }

    int userBudgetId;

    if (existingUserBudget != null) {
      // Update existing UserBudget
      await (db.update(db.userBudgets)
        ..where((ub) => ub.id.equals(existingUserBudget.id))).write(
        UserBudgetsCompanion(
          planned: Value(budget.planned),
          spent: Value(spentSofar),
        ),
      );

      userBudgetId = existingUserBudget.id;
    } else {
      // Insert new UserBudget
      userBudgetId = await db
          .into(db.userBudgets)
          .insert(
            UserBudgetsCompanion.insert(
              userId: Value(userId),
              budgetId: Value(budgetId),
              planned: budget.planned,
              spent: Value(spentSofar),
              startDate: startDate,
              endDate: endDate,
            ),
          );
    }

    // Now handle CategoryBudgets
    // final categoryTemplates =
    //     await (db.select(db.categoryBudgets)
    //           ..where((c) => c.userId.equals(userId))
    //           ..where(
    //             (c) => c.userBudgetId.isNull(),
    //           ) // Only templates (not linked)
    //           )
    //         .get();

    // TODO: Userbudget not null need to test
    final  categoryTemplates =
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
            await db.categoryBudget.put(existingCatBudget);
          }
        });
      } else {
        // Insert new
        await db.isar.writeTxn(() async {
          final newCategoryBudget =
              CategoryBudget()
                ..user.value = await db.user.get(userId)
                ..category.value = await db.category.get(catTemplate.category.value!.id)
                ..userBudget.value = await db.userBudget.get(userBudgetId)
                ..planned = catTemplate.planned;

          await db.categoryBudget.put(newCategoryBudget);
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

// await db.isar.writeTxn(() async {
//   final existingCatBudget =
//   await db.categoryBudget
//       .filter()
//       .userBudget((q) => q.idEqualTo(ub.id))
//       .category((q) => q.idEqualTo(cbd.id))
//       .findFirst();
//
//   if (existingCatBudget != null) {
//     // Update the existing category budget with new planned value
//     existingCatBudget.planned = catTemplate.budget;
//     await db.categoryBudget.put(existingCatBudget);
//   }
// });
//
