import 'package:flutter_test/flutter_test.dart';
import 'package:kuber/features/account/domain/account_repository.dart';
import 'package:kuber/features/account/presentation/account_viewmodel.dart';
import 'package:kuber/product/db/schema/account.schema.dart';

import '../../support/fixture.dart';

void main() {
  late Fixture f;
  setUp(() async => f = await Fixture.create());

  Future<Account> seed() async {
    final account =
        Account()
          ..name = 'Cash'
          ..balance = rs(100)
          ..createdAt = DateTime(2024);
    await f.accounts.save(account, userId: f.userId);
    return account;
  }

  test('lists and watches the user accounts', () async {
    await seed();
    expect((await f.accounts.getAll(f.userId)).single.name, 'Cash');
    expect(await f.accounts.watchAll(f.userId).first, hasLength(1));
    expect(await f.accounts.getAll('missing'), isEmpty);
  });

  test('adjusts the balance and rejects unknown accounts', () async {
    final account = await seed();
    await f.accounts.adjustBalance(account.id, rs(-30));
    expect((await f.account(account.id)).balance, rs(70));
    await expectLater(
      f.accounts.adjustBalance('missing', rs(1)),
      throwsA(isA<AccountNotFoundException>()),
    );
  });

  test('editing keeps createdAt', () async {
    final account = await seed();
    final model = AccountViewModel(accounts: f.accounts, session: f.session);
    addTearDown(model.dispose);

    await model.save.execute((
      existing: await f.account(account.id),
      form: {
        'name': 'Wallet',
        'balance': '250',
        'accountNumber': '1234',
        'type': 2,
      },
    ));

    expect(model.save.completed, isTrue);
    final saved = (await f.accounts.getAll(f.userId)).single;
    expect(saved.name, 'Wallet');
    expect(saved.balance, rs(250));
    expect(saved.accountNumber, '1234');
    expect(saved.createdAt, DateTime(2024));
    expect(saved.updatedAt, isNotNull);
  });

  test('a new card stores what is owed as negative', () async {
    final model = AccountViewModel(accounts: f.accounts, session: f.session);
    addTearDown(model.dispose);
    Future<Account> save(String balance, {Account? existing}) async {
      await model.save.execute((
        existing: existing,
        form: {'name': 'Card', 'balance': balance, 'type': 3},
      ));
      return (await f.accounts.getAll(f.userId)).single;
    }

    final card = await save('300');
    expect(card.balance, rs(-300));
    // An overpaid card keeps its credit when edited.
    expect((await save('50', existing: card)).balance, rs(50));
  });
}
