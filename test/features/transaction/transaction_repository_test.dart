import 'package:kuber/features/category/domain/category_repository.dart';
import 'package:kuber/product/db/schema/category.schema.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kuber/features/transaction/domain/transaction_draft.dart';
import 'package:kuber/product/db/schema/transaction_kind.dart';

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

  test('getInDays includes both whole days', () async {
    final rent = await f.addCategory();
    for (final at in [
      DateTime(2026, 1, 31, 23, 59),
      DateTime(2026, 2, 1),
      DateTime(2026, 2, 28, 23, 59),
      DateTime(2026, 3, 1),
    ]) {
      await f.addRawTransaction(rent, 10, at: at);
    }
    final rows = await f.transactions.getInDays(
      DateTime(2026, 2, 1),
      DateTime(2026, 2, 28),
      userId: f.userId,
    );
    expect(rows.map((t) => t.createdAt.day), [28, 1]);
  });

  test('records the direction and rejects unknown categories', () async {
    final cash = await f.addAccount();
    final pay = await f.addCategory(name: 'Pay', type: CategoryType.credit);
    final rent = await f.addCategory();
    TransactionDraft draft(String c) => TransactionDraft(
      accountId: cash.id,
      categoryId: c,
      amount: rs(10),
      createdAt: f.midMonth,
    );
    final tx = await f.transactions.create(draft(pay.id), userId: f.userId);
    expect(tx.kind, TransactionKind.income);
    final edited = await f.transactions.update(tx.id, draft(rent.id));
    expect(edited.kind, TransactionKind.expense);
    await expectLater(
      f.transactions.create(draft('missing'), userId: f.userId),
      throwsA(isA<CategoryNotFoundException>()),
    );
  });
}
