import 'package:drift/drift.dart';
import 'package:kuber/product/db/dao/transactions.dao.dart';
import 'package:kuber/product/db/db.dart';

/// Created by Balaji Malathi on 4/26/2025 at 21:16.
class BudgetCalculationService {
  final AppDatabase db;

  BudgetCalculationService(this.db);

  Future<void> updateBudgetsAfterTransaction(int tid) async {
    final now = DateTime.now();
    TransactionWithDetails? transactionDetails = await db.transactionDao.getTransactionById(tid);

    if(transactionDetails == null) {
      return;
    }

    Transaction transaction = transactionDetails.transaction;

    final budget =
        await (db.select(db.budgets)..where(
          (tbl) =>
              tbl.userId.equals(transaction.userId!) &
              tbl.startDate.isSmallerOrEqualValue(now) &
              tbl.endDate.isBiggerOrEqualValue(now),
        )).getSingleOrNull();

    if (budget != null) {
      await db
          .update(db.budgets)
          .replace(budget.copyWith(spent: budget.spent + transaction.amount));
    }

    if (transaction.category != null) {
      final catBudget =
          await (db.select(db.categoryBudgets)..where(
            (tbl) =>
                tbl.userId.equals(transaction.userId!) &
                tbl.categoryId.equals(transaction.category!),
          )).getSingleOrNull();

      if (catBudget != null) {
        await db
            .update(db.categoryBudgets)
            .replace(
              catBudget.copyWith(spent: catBudget.spent + transaction.amount),
            );
      }
    }
  }

  Future<Budget?> initializeBudgetsIfNeeded(int userId) async {

    final now = DateTime.now();

    final existing =
        await (db.select(db.budgets)..where(
          (tbl) =>
              tbl.userId.equals(userId) &
              tbl.startDate.isSmallerOrEqualValue(now) &
              tbl.endDate.isBiggerOrEqualValue(now),
        )).getSingleOrNull();

    if (existing == null) {
      final transactionsThisMonth =
          await (db.select(db.transactions)..where(
            (t) =>
                t.userId.equals(userId) &
                t.createdAt.month.equals(now.month) &
                t.createdAt.year.equals(now.year),
          )).get();

      final totalSpent = transactionsThisMonth.fold<double>(
        0,
        (sum, t) => sum + t.amount,
      );

      var budgetId = await db
          .into(db.budgets)
          .insert(
            BudgetsCompanion.insert(
              userId: userId,
              planned: 0,
              spent: Value(totalSpent),
              startDate: DateTime(now.year, now.month, 1),
              endDate: DateTime(now.year, now.month + 1, 0),
            ),
          );

      var budget =
          await (db.select(db.budgets)
            ..where((t) => t.id.equals(budgetId))).getSingleOrNull();

      return budget;
    }
    return existing;
  }
}
