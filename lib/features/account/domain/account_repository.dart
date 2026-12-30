import 'package:kuber/core/money/money.dart';
import 'package:kuber/product/db/schema/account.schema.dart';

class AccountNotFoundException implements Exception {
  const AccountNotFoundException(this.accountId);
  final String accountId;

  @override
  String toString() => 'Account $accountId not found';
}

abstract interface class AccountRepository {
  Stream<List<Account>> watchAll(String userId);
  Future<List<Account>> getAll(String userId);
  Future<void> save(Account account, {required String userId});
  Future<void> adjustBalance(String accountId, Money delta);
}
