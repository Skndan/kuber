import 'package:drift/drift.dart';

import 'base_entity.dart';
import '../tables/users.dart';

/// Created by Balaji Malathi on 4/26/2025 at 19:50.
class Budgets extends Table with BaseEntity {

  IntColumn get userId => integer().nullable().customConstraint('REFERENCES users(id)')();

  TextColumn get title => text().withLength(min: 1, max: 20)();

  RealColumn get planned => real()(); // Total planned budget

  TextColumn get period => text().withDefault(const Constant("monthly"))(); // daily, weekly, monthly, yearly

  IntColumn get alert => integer().nullable()();
}
