import 'package:kuber/product/db/schema/category.schema.dart';
import 'dart:io';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kuber/core/money/money.dart';
import 'package:kuber/product/db/app_database.dart';
import 'package:kuber/product/db/schema/transaction_kind.dart';

void main() {
  final created = DateTime(2026, 1, 2, 3, 4, 5, 6, 7);

  AppDatabase memory() {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    return db;
  }

  Future<void> addUser(AppDatabase db) => db
      .into(db.users)
      .insert(
        UsersCompanion.insert(
          id: 'u1',
          createdAt: created,
          updatedAt: created,
          dashboardWidgets: const Value(['a', 'b']),
        ),
      );

  Future<void> addAccount(AppDatabase db, {String userId = 'u1'}) => db
      .into(db.accounts)
      .insert(
        AccountsCompanion.insert(
          id: 'a1',
          userId: userId,
          balance: const Money(1050),
          createdAt: created,
          updatedAt: created,
        ),
      );

  test('stores money, lists and microseconds exactly', () async {
    final db = memory();
    await addUser(db);
    await addAccount(db);
    final user = await db.select(db.users).getSingle();
    final account = await db.select(db.accounts).getSingle();
    expect(user.dashboardWidgets, ['a', 'b']);
    expect(user.createdAt, created);
    expect(user.deletedAt, isNull);
    expect(account.balance, const Money(1050));
  });

  test('rejects a row that points at a missing user', () async {
    final db = memory();
    await expectLater(addAccount(db, userId: 'nobody'), throwsException);
  });

  test('a failure rolls back nested transactions', () async {
    final db = memory();
    await expectLater(
      db.transaction(() async {
        await db.transaction(() => addUser(db));
        throw Exception('boom');
      }),
      throwsException,
    );
    expect(await db.select(db.users).get(), isEmpty);
  });

  test('clear removes linked rows', () async {
    final db = memory();
    await addUser(db);
    await addAccount(db);
    await db.clear();
    expect(await db.select(db.users).get(), isEmpty);
    expect(await db.select(db.accounts).get(), isEmpty);
  });

  test('a file database uses WAL and a busy timeout', () async {
    final dir = await Directory.systemTemp.createTemp('kuber_db');
    addTearDown(() => dir.delete(recursive: true));
    final db = AppDatabase.file(File('${dir.path}/kuber.sqlite'));
    addTearDown(db.close);
    final journal =
        await db.customSelect('PRAGMA journal_mode').getSingle();
    final timeout =
        await db.customSelect('PRAGMA busy_timeout').getSingle();
    expect(journal.data.values.single.toString().toLowerCase(), 'wal');
    expect(timeout.data.values.single, 5000);
  });

  test('data survives closing and reopening the file', () async {
    final dir = await Directory.systemTemp.createTemp('kuber_db');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/kuber.sqlite');
    final first = AppDatabase.file(file);
    await addUser(first);
    await first.close();
    final second = AppDatabase.file(file);
    expect((await second.select(second.users).getSingle()).id, 'u1');
    await second.close();
  });

  test('upgrading from version 1 drops stored spending', () async {
    final dir = await Directory.systemTemp.createTemp('kuber_db');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/kuber.sqlite');
    final first = AppDatabase.file(file);
    await addUser(first);
    await first
        .into(first.categories)
        .insert(
          CategoriesCompanion.insert(
            id: 'c1',
            userId: 'u1',
            name: 'Pay',
            icon: '',
            color: 0,
            type: const Value(CategoryType.credit),
            createdAt: created,
            updatedAt: created,
          ),
        );
    await first
        .into(first.transactions)
        .insert(
          TransactionsCompanion.insert(
            id: 't1',
            userId: 'u1',
            categoryId: const Value('c1'),
            amount: const Money(100),
            tagIds: const [],
            source: 'manual',
            transactionType: TransactionKind.expense,
            createdAt: created,
            updatedAt: created,
          ),
        );
    await first.customStatement(
      "UPDATE transactions SET transaction_type = 'debit'",
    );
    await first.customStatement(
      'ALTER TABLE transactions DROP COLUMN to_account_id',
    );
    for (final table in ['user_budgets', 'category_budgets']) {
      await first.customStatement(
        'ALTER TABLE $table ADD COLUMN spent INTEGER NOT NULL DEFAULT 0',
      );
    }
    await first.customStatement('PRAGMA user_version = 1');
    await first.close();

    final second = AppDatabase.file(file);
    final tx = await second.select(second.transactions).getSingle();
    expect(tx.transactionType, TransactionKind.income);
    expect(tx.toAccountId, isNull);
    for (final table in ['user_budgets', 'category_budgets']) {
      final columns =
          await second.customSelect('PRAGMA table_info($table)').get();
      expect(
        columns.map((c) => c.read<String>('name')),
        isNot(contains('spent')),
      );
    }
    await second.close();
  });

  test('upgrading from version 2 turns debit into expense', () async {
    final dir = await Directory.systemTemp.createTemp('kuber_db');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/kuber.sqlite');
    final first = AppDatabase.file(file);
    await addUser(first);
    await first
        .into(first.transactions)
        .insert(
          TransactionsCompanion.insert(
            id: 't1',
            userId: 'u1',
            amount: const Money(100),
            tagIds: const [],
            source: 'manual',
            transactionType: TransactionKind.expense,
            createdAt: created,
            updatedAt: created,
          ),
        );
    await first.customStatement(
      "UPDATE transactions SET transaction_type = 'debit'",
    );
    await first.customStatement(
      'ALTER TABLE transactions DROP COLUMN to_account_id',
    );
    await first.customStatement('PRAGMA user_version = 2');
    await first.close();

    final second = AppDatabase.file(file);
    final tx = await second.select(second.transactions).getSingle();
    expect(tx.transactionType, TransactionKind.expense);
    expect(tx.toAccountId, isNull);
    await second.close();
  });
}
