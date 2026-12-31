import 'package:kuber/features/account/domain/account_repository.dart';
import 'package:kuber/product/db/schema/transaction.schema.dart';
import 'package:kuber/core/money/money.dart';
import 'package:kuber/product/db/schema/category.schema.dart';

/// How a transaction of [type] changes its account balance.
Money balanceDelta(CategoryType? type, Money amount) => switch (type) {
  null => Money.zero,
  CategoryType.credit => amount,
  _ => -amount,
};

/// The direction recorded on a transaction in a category of [type].
String transactionTypeFor(CategoryType? type) =>
    type == CategoryType.credit ? 'credit' : 'debit';

/// Moves [tx]'s account by its effect, or undoes that with [reverse].
Future<void> applyBalanceEffect(
  AccountRepository accounts,
  Transaction tx, {
  bool reverse = false,
}) async {
  final account = tx.account;
  final delta = balanceDelta(tx.category?.type, tx.amount);
  if (account == null || delta == Money.zero) return;
  await accounts.adjustBalance(account.id, reverse ? -delta : delta);
}
