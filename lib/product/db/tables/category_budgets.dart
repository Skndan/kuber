import 'package:drift/drift.dart';

import 'base_entity.dart';
import '../tables/users.dart';
import '../tables/category.dart';
import '../tables/budgets.dart';

/// Created by Balaji Malathi on 4/26/2025 at 20:20.
class CategoryBudgets extends Table with BaseEntity {

  IntColumn get userId => integer().customConstraint('REFERENCES users(id)')();

  IntColumn get categoryId => integer().customConstraint('REFERENCES category(id)')();

  IntColumn get budgetId => integer().customConstraint('REFERENCES budgets(id)')();

  RealColumn get planned => real().withDefault(const Constant(0))();

  RealColumn get spent => real().withDefault(const Constant(0))();
}
