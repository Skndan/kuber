import 'package:kuber/core/database/run_in_transaction.dart';
import 'package:kuber/features/session/domain/session_repository.dart';
import 'package:kuber/features/account/domain/account_repository.dart';
import 'package:kuber/features/budget/domain/apply_transaction_to_budgets_use_case.dart';
import 'package:kuber/features/transaction/domain/transaction_repository.dart';
import 'package:kuber/features/transaction/domain/transaction_draft.dart';
import 'package:kuber/product/db/schema/transaction.schema.dart';

class UpdateTransactionUseCase {
  UpdateTransactionUseCase({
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

  Future<Transaction> call(int id, TransactionDraft draft) =>
      _runInTransaction(() async {
        final old = await _transactions.get(id);
        if (old == null) throw TransactionNotFoundException(id);
        final oldCategory = old.category.value;
        final updated = await _transactions.update(id, draft);
        if (oldCategory != null) {
          await _applyToBudgets(
            userId: _session.userId,
            categoryId: oldCategory.id,
            amount: draft.amount - old.amount,
            date: draft.createdAt,
          );
        }
        return updated;
      });
}
