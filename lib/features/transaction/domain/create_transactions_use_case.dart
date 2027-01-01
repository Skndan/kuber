import 'package:kuber/core/database/run_in_transaction.dart';
import 'package:kuber/features/session/domain/session_repository.dart';
import 'package:kuber/features/account/domain/account_repository.dart';
import 'package:kuber/features/budget/domain/check_budget_alerts_use_case.dart';
import 'package:kuber/features/budget/domain/ensure_budget_periods_use_case.dart';
import 'package:kuber/features/transaction/domain/transaction_repository.dart';
import 'package:kuber/features/transaction/domain/transaction_draft.dart';
import 'package:kuber/features/transaction/domain/balance_delta.dart';

class CreateTransactionsUseCase {
  CreateTransactionsUseCase({
    required TransactionRepository transactions,
    required AccountRepository accounts,
    required EnsureBudgetPeriodsUseCase ensurePeriods,
    required SessionRepository session,
    required RunInTransaction runInTransaction,
    CheckBudgetAlertsUseCase? checkBudgetAlerts,
  }) : _transactions = transactions,
       _accounts = accounts,
       _ensurePeriods = ensurePeriods,
       _session = session,
       _runInTransaction = runInTransaction,
       _checkBudgetAlerts = checkBudgetAlerts;

  final TransactionRepository _transactions;
  final AccountRepository _accounts;
  final EnsureBudgetPeriodsUseCase _ensurePeriods;
  final SessionRepository _session;
  final RunInTransaction _runInTransaction;
  final CheckBudgetAlertsUseCase? _checkBudgetAlerts;

  /// Saves every draft with its balance change and budget period, or none.
  Future<void> call(List<TransactionDraft> drafts) async {
    await _runInTransaction(() async {
      final userId = _session.userId;
      for (final draft in drafts) {
        draft.validate();
        final tx = await _transactions.create(draft, userId: userId);
        await applyBalanceEffect(_accounts, tx);
        await _ensurePeriods(tx.createdAt, userId: userId);
      }
    });
    await _checkAlerts();
  }

  Future<void> _checkAlerts() async {
    try {
      await _checkBudgetAlerts?.call();
    } catch (_) {}
  }
}
