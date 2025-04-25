import 'package:drift/drift.dart';
import 'base_entity.dart';
import '../tables/users.dart';
import '../tables/accounts.dart';
import '../tables/category.dart';

/// Created by Balaji Malathi on 4/24/2025 at 19:56.
class Transactions extends Table with BaseEntity {
  IntColumn get userId => integer().nullable().customConstraint('NULL REFERENCES users(id)')();

  RealColumn get amount => real()();

  TextColumn get description => text().nullable()();

  IntColumn get account => integer().nullable().customConstraint('NULL REFERENCES accounts(id)')();

  IntColumn get category => integer().nullable().customConstraint('NULL REFERENCES category(id)')();

  TextColumn get tagIds => text().map(const StringListConverter())(); // Store as comma-separated

  TextColumn get paymentMode => text().nullable()(); // UPI, cash, etc.

  TextColumn get bank => text().nullable()();

  TextColumn get merchant => text().nullable()();

  TextColumn get location => text().nullable()(); // store as "lat,lng"

  TextColumn get source => text().withDefault(const Constant("manual"))(); // manual, sms, email, excel

  TextColumn get transactionMode => text().nullable()(); // upi, neft, rtgs

  TextColumn get transactionType => text().nullable()(); // credit, debit

  BoolColumn get isAiCategorized => boolean().withDefault(const Constant(false))();
}
