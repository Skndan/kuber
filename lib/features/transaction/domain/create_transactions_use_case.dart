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

  Future<void> call(List<TransactionDraft> drafts) async {
    final userId = _session.userId;
    final created = await _runInTransaction(
      () async => [
        for (final draft in drafts)
          await _transactions.create(draft, userId: userId),
      ],
    );
    await _runInTransaction(() async {
      for (var i = 0; i < drafts.length; i++) {
        final tx = created[i];
        if (tx.account.value == null) continue;
        await _accounts.adjustBalance(
          drafts[i].accountId,
          balanceDelta(tx.category.value?.type, tx.amount),
        );
        await _transactions.createLegacyCopy(drafts[i]);
      }
    });
    if (drafts.isEmpty) return;
    final last = drafts.last;
    await _applyToBudgets(
      userId: userId,
      categoryId: last.categoryId,
      amount: last.amount,
      date: last.createdAt,
    );
  }
}
