import 'package:kuber/core/database/run_in_transaction.dart';
import 'package:kuber/core/money/money.dart';
import 'package:kuber/features/account/domain/account_repository.dart';
import 'package:kuber/features/category/domain/category_repository.dart';
import 'package:kuber/features/session/domain/session_repository.dart';
import 'package:kuber/features/transaction/domain/balance_delta.dart';
import 'package:kuber/features/transaction/domain/transaction_repository.dart';
import 'package:kuber/product/db/schema/category.schema.dart';
import 'package:kuber/product/db/schema/transaction_kind.dart';

class SaveCategoryUseCase {
  SaveCategoryUseCase({
    required CategoryRepository categories,
    required TransactionRepository transactions,
    required AccountRepository accounts,
    required SessionRepository session,
    required RunInTransaction runInTransaction,
  }) : _categories = categories,
       _transactions = transactions,
       _accounts = accounts,
       _session = session,
       _runInTransaction = runInTransaction;

  final CategoryRepository _categories;
  final TransactionRepository _transactions;
  final AccountRepository _accounts;
  final SessionRepository _session;
  final RunInTransaction _runInTransaction;

  /// Saves [category]. A changed type also corrects the balances and
  /// direction of the transactions already in it.
  Future<void> call(Category category) => _runInTransaction(() async {
    final userId = _session.userId;
    // Read the stored type: the form edits the same object in place.
    final old =
        (await _categories.getAll(
          userId,
        )).where((c) => c.id == category.id).firstOrNull;
    await _categories.save(category, userId: userId);
    if (old == null || old.type == category.type) return;

    final totals = <String, Money>{};
    for (final tx in await _transactions.getForCategory(
      category.id,
      userId: userId,
    )) {
      if (tx.kind == TransactionKind.refund) continue;
      final id = tx.account?.id;
      if (id == null) continue;
      final change =
          balanceDelta(tx.kind, category.type, tx.amount) -
          balanceDelta(tx.kind, old.type, tx.amount);
      totals[id] = (totals[id] ?? Money.zero) + change;
    }
    for (final MapEntry(key: id, value: change) in totals.entries) {
      if (change != Money.zero) await _accounts.adjustBalance(id, change);
    }
    final kind = kindFor(category.type);
    if (kind != kindFor(old.type)) {
      await _transactions.setKind(category.id, kind, userId: userId);
    }
  });
}
