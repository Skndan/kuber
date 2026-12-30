import 'package:kuber/product/db/schema/transaction.schema.dart';

abstract interface class TransactionRepository {
  /// Transactions in the range, with their links loaded.
  Future<List<Transaction>> getBetween(
    DateTime start,
    DateTime end, {
    required int userId,
  });
}
