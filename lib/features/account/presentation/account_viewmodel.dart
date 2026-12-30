import 'package:kuber/core/base/base_model.dart';
import 'package:kuber/core/command/command.dart';
import 'package:kuber/product/db/schema/account.schema.dart';
import 'package:kuber/features/account/domain/account_repository.dart';
import 'package:kuber/features/session/domain/session_repository.dart';

typedef AccountInput = ({Account? existing, Map<String, dynamic> form});

class AccountViewModel extends BaseModel {
  AccountViewModel({
    required AccountRepository accounts,
    required SessionRepository session,
  }) : _accounts = accounts,
       _userId = session.userId {
    save = bindCommand(Command1((input) => guard(() => _save(input))));
  }

  final AccountRepository _accounts;
  final int _userId;
  late final Command1<void, AccountInput> save;
  late final Stream<List<Account>> accounts = _accounts.watchAll(_userId);

  Future<void> _save(AccountInput input) {
    final form = input.form;
    final account = input.existing ?? Account();
    if (input.existing != null) account.updatedAt = DateTime.now();
    account
      ..name = form["name"]?.toString() ?? ''
      ..accountNumber = form["accountNumber"]?.toString()
      ..balance = double.tryParse(form["balance"].toString()) ?? 0.0
      ..accountType =
          (AccountType()
            ..id = int.tryParse(form["type"].toString()) ?? 0
            ..name = form["accountType"]?.toString() ?? ''
            ..icon = form["icon"]?.toString() ?? '');
    return _accounts.save(account, userId: _userId);
  }
}
