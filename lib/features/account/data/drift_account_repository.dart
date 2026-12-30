import 'package:drift/drift.dart';
import 'package:kuber/core/money/money.dart';
import 'package:kuber/features/account/domain/account_repository.dart';
import 'package:kuber/product/db/app_database.dart';
import 'package:kuber/product/db/mappers.dart';
import 'package:kuber/product/db/schema/account.schema.dart';

class DriftAccountRepository implements AccountRepository {
  DriftAccountRepository(this._db);

  final AppDatabase _db;

  Selectable<Account> _forUser(String userId) => (_db.select(_db.accounts)
        ..where((t) => t.userId.equals(userId) & t.deletedAt.isNull())
        ..orderBy([
          (t) => OrderingTerm(expression: t.createdAt),
          (t) => OrderingTerm(expression: t.id),
        ]))
      .map((row) => row.toModel());

  @override
  Stream<List<Account>> watchAll(String userId) => _forUser(userId).watch();

  @override
  Future<List<Account>> getAll(String userId) => _forUser(userId).get();

  @override
  Future<void> save(Account account, {required String userId}) =>
      _db.into(_db.accounts).insertOnConflictUpdate(account.toRow(userId));

  @override
  Future<void> adjustBalance(String accountId, Money delta) =>
      _db.transaction(() async {
        final row =
            await (_db.select(_db.accounts)..where(
              (t) => t.id.equals(accountId) & t.deletedAt.isNull(),
            )).getSingleOrNull();
        if (row == null) throw AccountNotFoundException(accountId);
        await (_db.update(_db.accounts)
          ..where((t) => t.id.equals(accountId))).write(
          AccountsCompanion(
            balance: Value(row.balance + delta),
            updatedAt: Value(DateTime.now()),
          ),
        );
      });
}
