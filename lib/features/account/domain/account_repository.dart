import 'package:kuber/product/db/schema/account.schema.dart';

class AccountNotFoundException implements Exception {
  const AccountNotFoundException(this.accountId);
  final int accountId;

  @override
  String toString() => 'Account $accountId not found';
}

abstract interface class AccountRepository {
  Stream<List<Account>> watchAll(int userId);
  Future<List<Account>> getAll(int userId);
  Future<void> save(Account account, {required int userId});
  Future<void> adjustBalance(int accountId, double delta);
}
