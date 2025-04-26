import 'package:drift/drift.dart';

import '../db.dart';

import '../tables/transactions.dart'; // adjust path

part 'transactions.dao.g.dart';

/// Created by Balaji Malathi on 4/24/2025 at 19:59.
@DriftAccessor(tables: [Transactions])
class TransactionDao extends DatabaseAccessor<AppDatabase>
    with _$TransactionDaoMixin {
  TransactionDao(super.db);

  // Insert
  Future<int> insertTransaction(Insertable<Transaction> transaction) =>
      into(transactions).insert(transaction);

  // Update
  Future<bool> updateTransaction(Insertable<Transaction> transaction) =>
      update(transactions).replace(transaction);

  // Delete
  Future<int> deleteTransaction(int id) =>
      (delete(transactions)..where((t) => t.id.equals(id))).go();

  // Get by ID
  Future<TransactionWithDetails?> getTransactionById(int transactionId) {
    final query = select(transactions).join([
      leftOuterJoin(users, users.id.equalsExp(transactions.userId)),
      leftOuterJoin(accounts, accounts.id.equalsExp(transactions.account)),
      leftOuterJoin(category, category.id.equalsExp(transactions.category)),
    ])
      ..where(transactions.id.equals(transactionId))
      ..limit(1);

    return query.getSingleOrNull().then((row) {
      if (row == null) return null;

      return TransactionWithDetails(
        transaction: row.readTable(transactions),
        user: row.readTableOrNull(users),
        account: row.readTableOrNull(accounts),
        category: row.readTableOrNull(category),
      );
    });
  }

  // Watch all
  Stream<List<TransactionWithDetails>> watchAllTransactions() {
    final query = select(transactions).join([
      leftOuterJoin(users, users.id.equalsExp(transactions.userId)),
      leftOuterJoin(accounts, accounts.id.equalsExp(transactions.account)),
      leftOuterJoin(category, category.id.equalsExp(transactions.category)),
    ])
      ..orderBy([
        OrderingTerm.desc(transactions.createdAt),
      ]);

    return query.watch().map((rows) {
      return rows.map((row) {
        return TransactionWithDetails(
          transaction: row.readTable(transactions),
          user: row.readTableOrNull(users),
          account: row.readTableOrNull(accounts),
          category: row.readTableOrNull(category),
        );
      }).toList();
    });
  }

  // Get all
  Future<List<Transaction>> getAllTransactions() =>
      (select(transactions)
        ..orderBy([(t) => OrderingTerm.desc(t.createdAt)])).get();

  // Filter by category
  Stream<List<Transaction>> watchByCategory(int categoryId) =>
      (select(transactions)
        ..where((t) => t.category.equals(categoryId))).watch();

  // Filter by date range
  Stream<List<Transaction>> watchByDateRange(DateTime from, DateTime to) =>
      (select(transactions)
        ..where((t) => t.createdAt.isBetweenValues(from, to))).watch();

  // Filter by tag
  Future<List<Transaction>> getTransactionsByTag(String tagId) async {
    final all = await getAllTransactions();
    return all.where((t) => t.tagIds.contains(tagId)).toList();
  }

  // Latest N transactions
  Future<List<TransactionWithDetails>> fetchPaginatedTransactions({
    required int page,
    required int pageSize,
  }) async {
    final offset = (page - 1) * pageSize;

    final query = select(transactions)
        .join([
      leftOuterJoin(users, users.id.equalsExp(transactions.userId)),
      leftOuterJoin(accounts, accounts.id.equalsExp(transactions.account)),
      leftOuterJoin(category, category.id.equalsExp(transactions.category)),
    ])
      ..orderBy([
        OrderingTerm.desc(transactions.createdAt),
      ])
      ..limit(pageSize, offset: offset);

    return query.map((row) {
      return TransactionWithDetails(
        transaction: row.readTable(transactions),
        user: row.readTableOrNull(users),
        account: row.readTableOrNull(accounts),
        category: row.readTableOrNull(category),
      );
    }).get();
  }
}


class TransactionWithDetails {
  final Transaction transaction;
  final User? user;
  final Account? account;
  final CategoryData? category;

  TransactionWithDetails({
    required this.transaction,
    this.user,
    this.account,
    this.category,
  });
}
