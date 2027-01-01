import 'package:kuber/core/money/money.dart';
import 'package:kuber/core/base/base_model.dart';
import 'package:kuber/core/command/command.dart';
import 'package:kuber/product/db/schema/account.schema.dart';
import 'package:kuber/features/account/domain/account_repository.dart';
import 'package:kuber/features/session/domain/session_repository.dart';

/// Credit card, loan and mortgage, from the account type picker.
const _debtTypes = {3, 7, 8};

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
  final String _userId;
  late final Command1<void, AccountInput> save;
  late final Stream<List<Account>> accounts = _accounts.watchAll(_userId);

  Future<void> _save(AccountInput input) {
    final form = input.form;
    final account = input.existing ?? Account();
    final entered = Money.tryParse(form["balance"].toString()) ?? Money.zero;
    final type = int.tryParse(form["type"].toString()) ?? 0;
    // Spending lowers a balance, so what is owed must be stored as negative.
    // An existing account keeps its sign, as a card can be overpaid.
    final owed =
        input.existing == null &&
        _debtTypes.contains(type) &&
        entered > Money.zero;
    account
      ..name = form["name"]?.toString() ?? ''
      ..accountNumber = form["accountNumber"]?.toString()
      ..balance = owed ? -entered : entered
      ..accountType =
          (AccountType()
            ..id = type
            ..name = form["accountType"]?.toString() ?? ''
            ..icon = form["icon"]?.toString() ?? '');
    return _accounts.save(account, userId: _userId);
  }
}
