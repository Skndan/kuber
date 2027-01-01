import 'package:kuber/features/transaction/domain/balance_delta.dart';
import 'package:kuber/core/database/run_in_transaction.dart';
import 'package:kuber/features/account/domain/account_repository.dart';
import 'package:kuber/features/budget/domain/check_budget_alerts_use_case.dart';
import 'package:kuber/features/budget/domain/ensure_budget_periods_use_case.dart';
import 'package:kuber/features/transaction/domain/transaction_repository.dart';
import 'package:kuber/features/transaction/domain/transaction_draft.dart';
import 'package:kuber/product/db/schema/transaction.schema.dart';

class UpdateTransactionUseCase {
  UpdateTransactionUseCase({
    required TransactionRepository transactions,
    required AccountRepository accounts,
    required EnsureBudgetPeriodsUseCase ensurePeriods,
    required RunInTransaction runInTransaction,
    CheckBudgetAlertsUseCase? checkBudgetAlerts,
  }) : _transactions = transactions,
       _accounts = accounts,
       _ensurePeriods = ensurePeriods,
       _runInTransaction = runInTransaction,
       _checkBudgetAlerts = checkBudgetAlerts;

  final TransactionRepository _transactions;
  final AccountRepository _accounts;
  final EnsureBudgetPeriodsUseCase _ensurePeriods;
  final RunInTransaction _runInTransaction;
  final CheckBudgetAlertsUseCase? _checkBudgetAlerts;

  /// Reverses the old balance effect, then saves and applies the new one.
  Future<Transaction> call(String id, TransactionDraft draft) async {
    final updated = await _runInTransaction(() async {
      draft.validate();
      final old = await _transactions.get(id);
      if (old == null) throw TransactionNotFoundException(id);
      await applyBalanceEffect(_accounts, old, reverse: true);
      final updated = await _transactions.update(id, draft);
      await applyBalanceEffect(_accounts, updated);
      await _ensurePeriods(updated.createdAt, userId: updated.userId);
      return updated;
    });
    try {
      await _checkBudgetAlerts?.call();
    } catch (_) {}
    return updated;
  }
}
