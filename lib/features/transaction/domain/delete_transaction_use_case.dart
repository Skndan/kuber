import 'package:kuber/core/database/run_in_transaction.dart';
import 'package:kuber/features/account/domain/account_repository.dart';
import 'package:kuber/features/transaction/domain/balance_delta.dart';
import 'package:kuber/features/transaction/domain/transaction_repository.dart';

class DeleteTransactionUseCase {
  DeleteTransactionUseCase({
    required TransactionRepository transactions,
    required AccountRepository accounts,
    required RunInTransaction runInTransaction,
  }) : _transactions = transactions,
       _accounts = accounts,
       _runInTransaction = runInTransaction;

  final TransactionRepository _transactions;
  final AccountRepository _accounts;
  final RunInTransaction _runInTransaction;

  /// Undoes the transaction's balance effect and deletes it.
  Future<void> call(String id) => _runInTransaction(() async {
    final tx = await _transactions.get(id);
    if (tx == null) throw TransactionNotFoundException(id);
    await applyBalanceEffect(_accounts, tx, reverse: true);
    await _transactions.delete(id);
  });
}
