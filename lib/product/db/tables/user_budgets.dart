import 'package:drift/drift.dart';

import 'base_entity.dart';
import '../tables/budgets.dart';
import '../tables/users.dart';

/// Created by Balaji Malathi on 4/26/2025 at 19:50.
class UserBudgets extends Table with BaseEntity {

  IntColumn get userId => integer().nullable().customConstraint('REFERENCES users(id)')();

  IntColumn get budgetId => integer().nullable().customConstraint('REFERENCES budgets(id)')();

  RealColumn get planned => real()(); // Total planned budget

  RealColumn get spent => real().withDefault(const Constant(0))();

  DateTimeColumn get startDate => dateTime()();

  DateTimeColumn get endDate => dateTime()();
}
