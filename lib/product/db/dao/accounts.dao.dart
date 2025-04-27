import 'package:drift/drift.dart';

import '../db.dart';
import '../tables/accounts.dart';

part 'accounts.dao.g.dart';

/// Created by Balaji Malathi on 4/24/2025 at 15:58.
@DriftAccessor(tables: [Accounts])
class AccountsDao extends DatabaseAccessor<AppDatabase>
    with _$AccountsDaoMixin {
  AccountsDao(super.db);

  Future<int> insertAccount(AccountsCompanion newAccount) =>
      into(accounts).insert(newAccount);

  Future<List<Account>> getAllAccount(int userId) =>
      (select(accounts)..where((t) => t.userId.equals(userId))).get();

  Stream<List<Account>> watchAllAccount(int userId) =>
      (select(accounts)..where((t) => t.userId.equals(userId))).watch();

  Future deleteAccount(int id) =>
      (delete(accounts)..where((t) => t.id.equals(id))).go();

  Future<bool> updateAccount(AccountsCompanion accountCompanion) {
    return update(accounts).replace(accountCompanion);
  }
}
