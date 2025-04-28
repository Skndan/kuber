import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:kuber/product/db/tables/base_entity.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

import 'tables/accounts.dart';
import 'dao/accounts.dao.dart';
import 'tables/transactions.dart';
import 'dao/transactions.dao.dart';
import 'dao/category.dao.dart';
import 'tables/category.dart';
import 'tables/task.dart';
import 'dao/task_dao.dart';
import 'tables/user_budgets.dart';
import 'tables/users.dart';
import 'dao/users.dao.dart';
import 'tables/budgets.dart';
import 'tables/category_budgets.dart';

part 'db.g.dart';

/// Created by Balaji Malathi on 4/18/2025 at 23:17.
@DriftDatabase(tables: [Task, Users, Category, Accounts, Transactions, Budgets, CategoryBudgets, UserBudgets], daos: [TaskDao, UsersDao, CategoryDao, AccountsDao, TransactionDao])
class AppDatabase extends _$AppDatabase {
  AppDatabase._internal() : super(_openConnection());

  static final AppDatabase instance = AppDatabase._internal();

  @override
  int get schemaVersion => 15;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
    },
    onUpgrade: (m, from, to) async {

      if(from < 14) {
        await m.addColumn(budgets, budgets.alert);
      } else {

      for (final table in allTables) {
        await m.deleteTable(table.actualTableName);
      }
      await m.createAll();
      }
    },
  );
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dir = await getApplicationDocumentsDirectory();
    final dbPath = p.join(dir.path, 'app.db');
    return NativeDatabase(File(dbPath));
  });
}

final db = AppDatabase.instance;
