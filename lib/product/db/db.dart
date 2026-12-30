import 'dart:async';

import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';

import 'schema/account.schema.dart';
import 'schema/budget.schema.dart';
import 'schema/category.schema.dart';
import 'schema/categoryBudget.schema.dart';
import 'schema/transaction.schema.dart';
import 'schema/user.schema.dart';
import 'schema/userBudget.schema.dart';

class DatabaseException implements Exception {
  const DatabaseException(this.message);
  final String message;

  @override
  String toString() => 'DatabaseException: $message';
}

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  late Isar _isar;

  DatabaseService._internal();

  DatabaseService.withIsar(Isar isar) : _isar = isar;

  static const schemas = <CollectionSchema<dynamic>>[
    UserSchema,
    AccountSchema,
    CategorySchema,
    BudgetSchema,
    UserBudgetSchema,
    CategoryBudgetSchema,
    TransactionSchema,
  ];

  static const _writeZone = #kuberWriteTxn;

  static DatabaseService get instance => _instance;

  Future<void> init() async {
    if (Isar.instanceNames.contains('default')) {
      _isar = Isar.getInstance('default')!;
      return;
    }

    final dir = await getApplicationDocumentsDirectory();
    _isar = await Isar.open(
      schemas,
      directory: dir.path,
      inspector: kDebugMode,
    );
  }

  /// Runs [action] in a write transaction, joining the active one if present.
  Future<T> write<T>(Future<T> Function() action) async {
    if (identical(Zone.current[_writeZone], _isar)) return action();
    try {
      return await runZoned(
        () => _isar.writeTxn(action),
        zoneValues: {_writeZone: _isar},
      );
    } on IsarError catch (error) {
      throw DatabaseException(error.message);
    }
  }

  /// Deletes every stored record.
  Future<void> clear() => write(() => _isar.clear());

  // Accessor for the raw isar instance
  Isar get isar => _isar;

  // Collection accessors
  IsarCollection<User> get user => _isar.users;

  IsarCollection<Account> get account => _isar.accounts;

  IsarCollection<Category> get category => _isar.categorys;

  IsarCollection<Budget> get budget => _isar.budgets;

  IsarCollection<UserBudget> get userBudget => _isar.userBudgets;

  IsarCollection<CategoryBudget> get categoryBudget => _isar.categoryBudgets;

  IsarCollection<Transaction> get transaction => _isar.transactions;

  // Supabase Sync Helpers
  Future<void> syncWithSupabase() async {
    // example: await _syncUsers();
  }
}

final db = DatabaseService.instance;
