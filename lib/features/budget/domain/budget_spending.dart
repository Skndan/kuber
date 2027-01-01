import 'package:kuber/core/money/money.dart';
import 'package:kuber/features/budget/domain/budget_details.dart';
import 'package:kuber/features/budget/domain/budget_period.dart';
import 'package:kuber/product/db/schema/category.schema.dart';
import 'package:kuber/product/db/schema/transaction.schema.dart';
import 'package:kuber/product/db/schema/transaction_kind.dart';

/// Whether [tx] is a debit or debt expense, or a refund of one.
bool isSpend(Transaction tx) {
  if (tx.kind == TransactionKind.transfer ||
      tx.kind == TransactionKind.income) {
    return false;
  }
  final type = tx.category?.type;
  return type == CategoryType.debit || type == CategoryType.debt;
}

/// What [tx] adds to spending. A refund takes away.
Money spendAmount(Transaction tx) =>
    tx.kind == TransactionKind.refund ? -tx.amount : tx.amount;

bool _inPeriod(BudgetDetails details, Transaction tx) {
  final budget = details.userBudget;
  return !tx.createdAt.isBefore(startOfDay(budget.startDate)) &&
      tx.createdAt.isBefore(nextDay(budget.endDate));
}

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
  if (!_inPeriod(details, tx)) return false;
  final tracked = details.categoryBudget ?? const <CategoryWiseBudget>[];
  if (tracked.isEmpty) {
    return type == CategoryType.debit || type == CategoryType.debt;
  }
  return tracked.any((c) => c.category.id == category.id);
}

/// Debit or debt spend in the period that [details] does not track.
bool isUntrackedSpend(BudgetDetails details, Transaction tx) {
  final tracked = details.categoryBudget ?? const <CategoryWiseBudget>[];
  return tracked.isNotEmpty &&
      isSpend(tx) &&
      _inPeriod(details, tx) &&
      !countsToward(details, tx);
}

/// Net spending per category, largest first. Fully refunded ones are left out.
List<({Category category, Money amount})> spendByCategory(
  Iterable<Transaction> rows,
) {
  final totals = <String, ({Category category, Money amount})>{};
  for (final tx in rows.where(isSpend)) {
    final category = tx.category!;
    final before = totals[category.id]?.amount ?? Money.zero;
    totals[category.id] = (
      category: category,
      amount: before + spendAmount(tx),
    );
  }
  return totals.values.where((t) => t.amount > Money.zero).toList()
    ..sort((a, b) => b.amount.paise.compareTo(a.amount.paise));
}

/// Sets the spending of [details] and of each of its categories from [rows].
void fillSpending(BudgetDetails details, Iterable<Transaction> rows) {
  final byCategory = <String, Money>{};
  var total = Money.zero;
  var untracked = Money.zero;
  for (final tx in rows) {
    if (countsToward(details, tx)) {
      final id = tx.category!.id;
      byCategory[id] = (byCategory[id] ?? Money.zero) + spendAmount(tx);
      total += spendAmount(tx);
    } else if (isUntrackedSpend(details, tx)) {
      untracked += spendAmount(tx);
    }
  }
  details.userBudget.spent = total;
  details.untrackedSpent = untracked;
  for (final c in details.categoryBudget ?? const <CategoryWiseBudget>[]) {
    c.categoryBudget.spent = byCategory[c.category.id] ?? Money.zero;
  }
}
