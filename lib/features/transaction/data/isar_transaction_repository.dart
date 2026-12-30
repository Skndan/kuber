import 'package:isar/isar.dart';
import 'package:kuber/product/db/db.dart';
import 'package:kuber/product/db/schema/transaction.schema.dart';
import 'package:kuber/product/db/schema/user.schema.dart';
import 'package:kuber/features/transaction/domain/transaction_repository.dart';
import 'package:kuber/features/transaction/domain/transaction_draft.dart';

class IsarTransactionRepository implements TransactionRepository {
  IsarTransactionRepository(this._db);

  final DatabaseService _db;

  QueryBuilder<Transaction, Transaction, QAfterFilterCondition> _forUser(
    int userId,
  ) => _db.transaction.filter().user((q) => q.idEqualTo(userId));

  Future<Transaction> _load(Transaction tx) async {
    await tx.user.load();
    await tx.account.load();
    await tx.category.load();
    return tx;
  }

  Future<List<Transaction>> _loadAll(List<Transaction> rows) async => [
    for (final tx in rows) await _load(tx),
  ];

  Future<Transaction> _save(Transaction tx, TransactionDraft draft) async {
    final account = await _db.account.get(draft.accountId);
    tx
      ..amount = draft.amount
      ..createdAt = draft.createdAt
      ..description = draft.description
      ..merchant = draft.merchant
      ..paymentMode = draft.paymentMode
      ..account.value = account
      ..category.value = await _db.category.get(draft.categoryId);
    await _db.transaction.put(tx);
    await tx.user.save();
    await tx.account.save();
    await tx.category.save();
    return tx;
  }

  @override
  Stream<List<Transaction>> watchAll(int userId) =>
      _forUser(userId).watch(fireImmediately: true).asyncMap(_loadAll);

  @override
  Stream<List<Transaction>> watchRecent(int userId, {int limit = 5}) =>
      _forUser(userId)
          .sortByCreatedAtDesc()
          .limit(limit)
          .watch(fireImmediately: true)
          .asyncMap(_loadAll);

  @override
  Future<Transaction?> get(int id) async {
    final tx = await _db.transaction.get(id);
    return tx == null ? null : _load(tx);
  }

  @override
  Future<List<Transaction>> getBetween(
    DateTime start,
    DateTime end, {
    required int userId,
  }) async => _loadAll(
    await _forUser(userId)
        .createdAtBetween(start, end, includeLower: false, includeUpper: false)
        .findAll(),
  );

  @override
  Future<Transaction> create(TransactionDraft draft, {required int userId}) =>
      _db.write(() async {
        final tx = Transaction()..user.value = await _db.user.get(userId);
        return _save(tx, draft);
      });

  @override
  Future<Transaction> update(int id, TransactionDraft draft) =>
      _db.write(() async {
        final tx = await get(id);
        if (tx == null) throw TransactionNotFoundException(id);
        tx.updatedAt = DateTime.now();
        return _save(tx, draft);
      });

  @override
  Future<void> createLegacyCopy(TransactionDraft draft) => _db.write(
    () => _db.transaction.put(Transaction()..amount = draft.amount),
  );
}
