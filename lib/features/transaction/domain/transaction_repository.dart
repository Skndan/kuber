import 'package:kuber/product/db/schema/transaction.schema.dart';
import 'package:kuber/features/transaction/domain/transaction_draft.dart';

class TransactionNotFoundException implements Exception {
  const TransactionNotFoundException(this.transactionId);
  final int transactionId;

  @override
  String toString() => 'Transaction $transactionId not found';
}

/// Every returned transaction has its links loaded.
abstract interface class TransactionRepository {
  Stream<List<Transaction>> watchAll(int userId);
  Stream<List<Transaction>> watchRecent(int userId, {int limit = 5});
  Future<Transaction?> get(int id);
  Future<List<Transaction>> getBetween(
    DateTime start,
    DateTime end, {
    required int userId,
  });
  Future<Transaction> create(TransactionDraft draft, {required int userId});
  Future<Transaction> update(int id, TransactionDraft draft);
  Future<void> createLegacyCopy(TransactionDraft draft);
}
