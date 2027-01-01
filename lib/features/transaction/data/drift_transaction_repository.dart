import 'package:kuber/features/budget/domain/budget_period.dart';
import 'package:kuber/features/category/domain/category_repository.dart';
import 'package:kuber/features/transaction/domain/balance_delta.dart';
import 'package:drift/drift.dart';
import 'package:kuber/features/account/domain/account_repository.dart';
import 'package:kuber/features/transaction/domain/transaction_draft.dart';
import 'package:kuber/features/transaction/domain/transaction_repository.dart';
import 'package:kuber/product/db/app_database.dart';
import 'package:kuber/product/db/converters.dart';
import 'package:kuber/product/db/mappers.dart';
import 'package:kuber/product/db/schema/category.schema.dart';
import 'package:kuber/product/db/schema/transaction.schema.dart';
import 'package:kuber/product/db/schema/transaction_kind.dart';

class DriftTransactionRepository implements TransactionRepository {
  DriftTransactionRepository(this._db);

  final AppDatabase _db;

  static const _instant = InstantConverter();

  late final _toAccounts = _db.alias(_db.accounts, 'to_accounts');

  /// Live transactions matching [filter], newest first, with links loaded.
  Selectable<Transaction> _query(Expression<bool> filter, {int? limit}) {
    final transactions = _db.transactions;
    final query =
        _db.select(transactions).join([
            leftOuterJoin(
              _db.accounts,
              _db.accounts.id.equalsExp(transactions.accountId),
            ),
            leftOuterJoin(
              _toAccounts,
              _toAccounts.id.equalsExp(transactions.toAccountId),
            ),
            leftOuterJoin(
              _db.categories,
              _db.categories.id.equalsExp(transactions.categoryId),
            ),
          ])
          ..where(filter & transactions.deletedAt.isNull())
          ..orderBy([
            OrderingTerm.desc(transactions.createdAt),
            OrderingTerm.desc(transactions.id),
          ]);
    if (limit != null) query.limit(limit);
    return query.map(
      (row) => row
          .readTable(transactions)
          .toModel(
            account: row.readTableOrNull(_db.accounts),
            toAccount: row.readTableOrNull(_toAccounts),
            category: row.readTableOrNull(_db.categories),
          ),
    );
  }

  Expression<bool> _ofUser(String userId) =>
      _db.transactions.userId.equals(userId);

  Future<AccountRow> _account(String id) async {
    final account =
        await (_db.select(_db.accounts)..where(
          (t) => t.id.equals(id) & t.deletedAt.isNull(),
        )).getSingleOrNull();
    if (account == null) throw AccountNotFoundException(id);
    return account;
  }

  Future<CategoryRow?> _category(String? id) async {
    if (id == null) return null;
    final category =
        await (_db.select(_db.categories)..where(
          (t) => t.id.equals(id) & t.deletedAt.isNull(),
        )).getSingleOrNull();
    if (category == null) throw CategoryNotFoundException(id);
    return category;
  }

  Future<Transaction> _save(Transaction tx, TransactionDraft draft) async {
    final account = await _account(draft.accountId);
    final kind = draft.kind ?? TransactionKind.expense;
    CategoryRow? category;
    AccountRow? toAccount;
    if (kind == TransactionKind.transfer) {
      toAccount = await _account(draft.toAccountId!);
    } else {
      category = await _category(draft.categoryId);
      if (category == null) {
        throw const FormatException('Category is required');
      }
      if (kind == TransactionKind.refund &&
          category.type == CategoryType.credit) {
        throw const FormatException('Refunds need a spending category');
      }
    }
    final resolved =
        draft.kind ??
        (category == null
            ? TransactionKind.expense
            : kindFor(category.type));
    tx
      ..amount = draft.amount
      ..createdAt = draft.createdAt
      ..description = draft.description
      ..merchant = draft.merchant
      ..paymentMode = draft.paymentMode
      ..account = account.toModel()
      ..toAccount = toAccount?.toModel()
      ..category = category?.toModel()
      ..kind = resolved;
    await _db.into(_db.transactions).insertOnConflictUpdate(tx.toRow());
    return tx;
  }

  @override
  Stream<List<Transaction>> watchAll(String userId) =>
      _query(_ofUser(userId)).watch();

  @override
  Stream<List<Transaction>> watchRecent(String userId, {int limit = 5}) =>
      _query(_ofUser(userId), limit: limit).watch();

  @override
  Future<Transaction?> get(String id) =>
      _query(_db.transactions.id.equals(id)).getSingleOrNull();

  @override
  Future<List<Transaction>> getInDays(
    DateTime firstDay,
    DateTime lastDay, {
    required String userId,
  }) =>
      _query(
        _ofUser(userId) &
            _db.transactions.createdAt.isBiggerOrEqualValue(
              _instant.toSql(startOfDay(firstDay)),
            ) &
            _db.transactions.createdAt.isSmallerThanValue(
              _instant.toSql(nextDay(lastDay)),
            ),
      ).get();

  @override
  Future<Transaction> create(
    TransactionDraft draft, {
    required String userId,
  }) => _db.transaction(() => _save(Transaction()..userId = userId, draft));

  @override
  Future<Transaction> update(String id, TransactionDraft draft) =>
      _db.transaction(() async {
        final tx = await get(id);
        if (tx == null) throw TransactionNotFoundException(id);
        return _save(tx, draft);
      });

  @override
  Future<void> delete(String id) async {
    final now = Value(DateTime.now());
    final changed = await (_db.update(_db.transactions)..where(
      (t) => t.id.equals(id) & t.deletedAt.isNull(),
    )).write(TransactionsCompanion(deletedAt: now, updatedAt: now));
    if (changed == 0) throw TransactionNotFoundException(id);
  }

  @override
  Future<List<Transaction>> getForCategory(
    String categoryId, {
    required String userId,
  }) =>
      _query(
        _ofUser(userId) & _db.transactions.categoryId.equals(categoryId),
      ).get();

  @override
  Future<void> setKind(
    String categoryId,
    TransactionKind kind, {
    required String userId,
  }) => (_db.update(_db.transactions)..where(
    (t) =>
        t.userId.equals(userId) &
        t.categoryId.equals(categoryId) &
        t.deletedAt.isNull() &
        t.transactionType.equalsValue(TransactionKind.refund).not(),
  )).write(
    TransactionsCompanion(
      transactionType: Value(kind),
      updatedAt: Value(DateTime.now()),
    ),
  );
}
