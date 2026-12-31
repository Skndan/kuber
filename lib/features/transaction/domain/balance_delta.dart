import 'package:kuber/features/account/domain/account_repository.dart';
import 'package:kuber/product/db/schema/transaction.schema.dart';
import 'package:kuber/core/money/money.dart';
import 'package:kuber/product/db/schema/category.schema.dart';
import 'package:kuber/product/db/schema/transaction_kind.dart';

/// How a transaction of [kind] and [type] changes its source account.
Money balanceDelta(TransactionKind kind, CategoryType? type, Money amount) =>
    switch (kind) {
      TransactionKind.transfer => -amount,
      TransactionKind.refund => amount,
      _ => switch (type) {
        null => Money.zero,
        CategoryType.credit => amount,
        _ => -amount,
      },
    };

/// The kind recorded on a transaction in a category of [type].
TransactionKind kindFor(CategoryType? type) =>
    type == CategoryType.credit ? TransactionKind.income : TransactionKind.expense;

/// Moves [tx]'s accounts by its effect, or undoes that with [reverse].
Future<void> applyBalanceEffect(
  AccountRepository accounts,
  Transaction tx, {
  bool reverse = false,
}) async {
  final account = tx.account;
  final delta = balanceDelta(tx.kind, tx.category?.type, tx.amount);
  if (account != null && delta != Money.zero) {
    await accounts.adjustBalance(account.id, reverse ? -delta : delta);
  }
  final to = tx.toAccount;
  if (tx.kind == TransactionKind.transfer && to != null) {
    await accounts.adjustBalance(to.id, reverse ? -tx.amount : tx.amount);
  }
}
