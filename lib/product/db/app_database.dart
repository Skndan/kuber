import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:kuber/core/money/money.dart';
import 'package:kuber/product/db/converters.dart';
import 'package:kuber/product/db/schema/category.schema.dart';
import 'package:kuber/product/db/schema/transaction_kind.dart';
import 'package:kuber/product/db/tables.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    Users,
    Accounts,
    Categories,
    Budgets,
    UserBudgets,
    CategoryBudgets,
    Transactions,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  /// Runs queries on a background isolate.
  AppDatabase.file(File file) : super(NativeDatabase.createInBackground(file));

  static Future<AppDatabase> open() async {
    final dir = await getApplicationSupportDirectory();
    return AppDatabase.file(File(p.join(dir.path, 'kuber.sqlite')));
  }

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await m.dropColumn(userBudgets, 'spent');
        await m.dropColumn(categoryBudgets, 'spent');
        await customStatement(
          "UPDATE transactions SET transaction_type = 'credit' "
          "WHERE category_id IN (SELECT id FROM categories WHERE type = 'credit')",
        );
      }
      if (from < 3) {
        await m.addColumn(transactions, transactions.toAccountId);
        await customStatement(
          "UPDATE transactions SET transaction_type = "
          "CASE transaction_type WHEN 'credit' THEN 'income' ELSE 'expense' END",
        );
      }
    },
    beforeOpen: (_) async {
      await customStatement('PRAGMA foreign_keys = ON');
      await customStatement('PRAGMA journal_mode = WAL');
      await customStatement('PRAGMA busy_timeout = 5000');
    },
  );

  /// Makes every watched query read again, for rows written by another
  /// connection such as the home-screen widget's.
  void refreshStreams() => markTablesUpdated(allTables);

  /// Permanently deletes every stored record.
  Future<void> clear() => transaction(() async {
    await customStatement('PRAGMA defer_foreign_keys = ON');
    for (final table in allTables) {
      await delete(table).go();
    }
  });
}
