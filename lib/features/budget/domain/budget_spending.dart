import 'package:kuber/core/money/money.dart';
import 'package:kuber/features/budget/domain/budget_details.dart';
import 'package:kuber/features/budget/domain/budget_period.dart';
import 'package:kuber/product/db/schema/category.schema.dart';
import 'package:kuber/product/db/schema/transaction.schema.dart';

/// Whether [tx] is spending in the period of [details].
///
/// A budget with categories counts those categories. One without counts
/// every debit and debt transaction. Credit never counts.
bool countsToward(BudgetDetails details, Transaction tx) {
  final category = tx.category;
  final type = category?.type;
  if (category == null || type == null || type == CategoryType.credit) {
    return false;
  }
  final budget = details.userBudget;
  if (tx.createdAt.isBefore(startOfDay(budget.startDate)) ||
      !tx.createdAt.isBefore(nextDay(budget.endDate))) {
    return false;
  }
  final tracked = details.categoryBudget ?? const <CategoryWiseBudget>[];
  if (tracked.isEmpty) {
    return type == CategoryType.debit || type == CategoryType.debt;
  }
  return tracked.any((c) => c.category.id == category.id);
}

/// Sets the spending of [details] and of each of its categories from [rows].
void fillSpending(BudgetDetails details, Iterable<Transaction> rows) {
  final byCategory = <String, Money>{};
  var total = Money.zero;
  for (final tx in rows.where((tx) => countsToward(details, tx))) {
    final id = tx.category!.id;
    byCategory[id] = (byCategory[id] ?? Money.zero) + tx.amount;
    total += tx.amount;
  }
  details.userBudget.spent = total;
  for (final c in details.categoryBudget ?? const <CategoryWiseBudget>[]) {
    c.categoryBudget.spent = byCategory[c.category.id] ?? Money.zero;
  }
}
