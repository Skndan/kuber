import 'package:isar/isar.dart';
import 'package:kuber/product/db/db.dart';
import 'package:kuber/product/db/schema/transaction.schema.dart';
import 'package:kuber/product/db/schema/user.schema.dart';
import 'package:kuber/features/transaction/domain/transaction_repository.dart';

class IsarTransactionRepository implements TransactionRepository {
  IsarTransactionRepository(this._db);

  final DatabaseService _db;

  Future<Transaction> _load(Transaction tx) async {
    await tx.user.load();
    await tx.account.load();
    await tx.category.load();
    return tx;
  }

  @override
  Future<List<Transaction>> getBetween(
    DateTime start,
    DateTime end, {
    required int userId,
  }) async {
    final rows =
        await _db.transaction
            .filter()
            .user((q) => q.idEqualTo(userId))
            .createdAtBetween(
              start,
              end,
              includeLower: false,
              includeUpper: false,
            )
            .findAll();
    return [for (final tx in rows) await _load(tx)];
  }
}
