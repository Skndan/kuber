import 'package:flutter_test/flutter_test.dart';
import 'package:kuber/features/transaction/domain/transaction_draft.dart';

import '../../support/fixture.dart';

void main() {
  late Fixture f;
  setUp(() async => f = await Fixture.create());

  test('creates, reads and updates with links loaded', () async {
    final cash = await f.addAccount();
    final bank = await f.addAccount();
    final rent = await f.addCategory();
    TransactionDraft draft(String account, int amount) => TransactionDraft(
      accountId: account,
      categoryId: rent.id,
      amount: rs(amount),
      createdAt: f.midMonth,
    );

    final created = await f.transactions.create(
      draft(cash.id, 100),
      userId: f.userId,
    );
    final loaded = await f.db.transaction(() => f.transactions.get(created.id));
    expect(loaded!.account!.id, cash.id);
    expect(loaded.category!.id, rent.id);
    expect(loaded.userId, f.userId);

    final updated = await f.transactions.update(
      created.id,
      draft(bank.id, 150),
    );
    expect(updated.amount, rs(150));
    expect(updated.account!.id, bank.id);
    expect(await f.transactions.watchAll(f.userId).first, hasLength(1));
  });

  test('recent transactions come newest first', () async {
    final rent = await f.addCategory();
    for (var day = 1; day <= 6; day++) {
      await f.addRawTransaction(rent, day, at: DateTime(2026, 1, day));
    }
    final recent = await f.transactions.watchRecent(f.userId).first;
    expect(recent.map((t) => t.amount), [6, 5, 4, 3, 2].map(rs));
  });
}
