import 'package:isar/isar.dart';
import 'package:kuber/product/db/db.dart';
import 'package:kuber/product/db/schema/account.schema.dart';
import 'package:kuber/product/db/schema/user.schema.dart';
import 'package:kuber/features/account/domain/account_repository.dart';

class IsarAccountRepository implements AccountRepository {
  IsarAccountRepository(this._db);

  final DatabaseService _db;

  QueryBuilder<Account, Account, QAfterFilterCondition> _forUser(int userId) =>
      _db.account.filter().user((q) => q.idEqualTo(userId));

  @override
  Stream<List<Account>> watchAll(int userId) =>
      _forUser(userId).watch(fireImmediately: true);

  @override
  Future<List<Account>> getAll(int userId) => _forUser(userId).findAll();

  @override
  Future<void> save(Account account, {required int userId}) =>
      _db.write(() async {
        account.user.value = await _db.user.get(userId);
        await _db.account.put(account);
        await account.user.save();
      });

  @override
  Future<void> adjustBalance(int accountId, double delta) =>
      _db.write(() async {
        final account = await _db.account.get(accountId);
        if (account == null) throw AccountNotFoundException(accountId);
        account.balance = (account.balance ?? 0.0) + delta;
        await _db.account.put(account);
      });
}
