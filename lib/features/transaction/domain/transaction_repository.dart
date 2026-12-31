import 'package:kuber/product/db/schema/transaction.schema.dart';
import 'package:kuber/product/db/schema/transaction_kind.dart';
import 'package:kuber/features/transaction/domain/transaction_draft.dart';

class TransactionNotFoundException implements Exception {
  const TransactionNotFoundException(this.transactionId);
  final String transactionId;

  @override
  String toString() => 'Transaction $transactionId not found';
}

/// Every returned transaction has its links loaded.
abstract interface class TransactionRepository {
  Stream<List<Transaction>> watchAll(String userId);
  Stream<List<Transaction>> watchRecent(String userId, {int limit = 5});
  Future<Transaction?> get(String id);

  /// Transactions on any calendar day from [firstDay] through [lastDay].
  Future<List<Transaction>> getInDays(
    DateTime firstDay,
    DateTime lastDay, {
    required String userId,
  });
  Future<Transaction> create(TransactionDraft draft, {required String userId});
  Future<Transaction> update(String id, TransactionDraft draft);

  /// Hides the transaction and keeps a deleted row for sync.
  Future<void> delete(String id);

  Future<List<Transaction>> getForCategory(
    String categoryId, {
    required String userId,
  });
  Future<void> setKind(
    String categoryId,
    TransactionKind kind, {
    required String userId,
  });
}
