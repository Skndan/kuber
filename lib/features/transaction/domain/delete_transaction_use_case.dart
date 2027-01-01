import 'package:kuber/core/database/run_in_transaction.dart';
import 'package:kuber/features/account/domain/account_repository.dart';
import 'package:kuber/features/budget/domain/check_budget_alerts_use_case.dart';
import 'package:kuber/features/transaction/domain/balance_delta.dart';
import 'package:kuber/features/transaction/domain/transaction_repository.dart';

class DeleteTransactionUseCase {
  DeleteTransactionUseCase({
    required TransactionRepository transactions,
    required AccountRepository accounts,
    required RunInTransaction runInTransaction,
    CheckBudgetAlertsUseCase? checkBudgetAlerts,
  }) : _transactions = transactions,
       _accounts = accounts,
       _runInTransaction = runInTransaction,
       _checkBudgetAlerts = checkBudgetAlerts;

  final TransactionRepository _transactions;
  final AccountRepository _accounts;
  final RunInTransaction _runInTransaction;
  final CheckBudgetAlertsUseCase? _checkBudgetAlerts;

  /// Undoes the transaction's balance effect and deletes it.
  Future<void> call(String id) async {
    await _runInTransaction(() async {
      final tx = await _transactions.get(id);
      if (tx == null) throw TransactionNotFoundException(id);
      await applyBalanceEffect(_accounts, tx, reverse: true);
      await _transactions.delete(id);
    });
    try {
      await _checkBudgetAlerts?.call();
    } catch (_) {}
  }
}
