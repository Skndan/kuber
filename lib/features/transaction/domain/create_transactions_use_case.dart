import 'package:kuber/core/database/run_in_transaction.dart';
import 'package:kuber/features/session/domain/session_repository.dart';
import 'package:kuber/features/account/domain/account_repository.dart';
import 'package:kuber/features/budget/domain/apply_transaction_to_budgets_use_case.dart';
import 'package:kuber/features/transaction/domain/transaction_repository.dart';
import 'package:kuber/features/transaction/domain/transaction_draft.dart';
import 'package:kuber/features/transaction/domain/balance_delta.dart';

class CreateTransactionsUseCase {
  CreateTransactionsUseCase({
    required TransactionRepository transactions,
    required AccountRepository accounts,
    required ApplyTransactionToBudgetsUseCase applyToBudgets,
    required SessionRepository session,
    required RunInTransaction runInTransaction,
  }) : _transactions = transactions,
       _accounts = accounts,
       _applyToBudgets = applyToBudgets,
       _session = session,
       _runInTransaction = runInTransaction;

  final TransactionRepository _transactions;
  final AccountRepository _accounts;
  final ApplyTransactionToBudgetsUseCase _applyToBudgets;
  final SessionRepository _session;
  final RunInTransaction _runInTransaction;

  /// Saves every draft with its balance and budget effect, or none of them.
  Future<void> call(List<TransactionDraft> drafts) =>
      _runInTransaction(() async {
        final userId = _session.userId;
        for (final draft in drafts) {
          final tx = await _transactions.create(draft, userId: userId);
          final type = tx.category.value?.type;
          await _accounts.adjustBalance(
            draft.accountId,
            balanceDelta(type, draft.amount),
          );
          await _applyToBudgets(
            userId: userId,
            categoryId: draft.categoryId,
            amount: draft.amount,
            date: draft.createdAt,
          );
        }
      });
}
