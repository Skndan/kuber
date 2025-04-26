import 'package:drift/drift.dart';

import 'base_entity.dart';
import '../tables/users.dart';

/// Created by Balaji Malathi on 4/26/2025 at 19:50.
class Budgets extends Table with BaseEntity {

  IntColumn get userId => integer().customConstraint('REFERENCES users(id)')();

  RealColumn get planned => real()(); // Total planned budget

  RealColumn get spent => real().withDefault(const Constant(0))();

  DateTimeColumn get startDate => dateTime()();

  DateTimeColumn get endDate => dateTime()();

  BoolColumn get isRecurring => boolean().withDefault(const Constant(false))();
}
