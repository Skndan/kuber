import 'package:flutter_test/flutter_test.dart';
import 'package:kuber/product/db/db.dart';
import 'package:kuber/product/db/schema/account.schema.dart';

import '../../support/test_database.dart';

void main() {
  test('a nested write joins the outer transaction', () async {
    final db = await openTestDatabase();
    await db.write(
      () => db.write(() => db.account.put(Account()..name = 'Cash')),
    );
    expect(await db.account.count(), 1);
  });

  test('a failure rolls back every joined write', () async {
    final db = await openTestDatabase();
    await expectLater(
      db.write(() async {
        await db.write(() => db.account.put(Account()));
        throw Exception('boom');
      }),
      throwsException,
    );
    expect(await db.account.count(), 0);
  });

  test('an Isar error surfaces as a DatabaseException', () async {
    final db = await openTestDatabase();
    await expectLater(
      db.write(() => db.isar.writeTxn(() async {})),
      throwsA(isA<DatabaseException>()),
    );
  });
}
