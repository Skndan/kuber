import 'package:isar/isar.dart';
import 'package:kuber/product/db/schema/user.schema.dart';

import 'budget.schema.dart';
import 'categoryBudget.schema.dart';

part 'userBudget.schema.g.dart';

/// Created by Balaji Malathi on 5/1/2025 at 12:21.
@Collection()
class UserBudget {

  Id id = Isar.autoIncrement;

  @Index()
  final user = IsarLink<User>();

  @Index()
  final budget = IsarLink<Budget>();

  double planned = 0;
  double spent = 0;
  DateTime startDate = DateTime.now();
  DateTime endDate = DateTime.now();

  bool isSynced = false;
  DateTime createdAt = DateTime.now();
  DateTime? updatedAt;

  @Backlink(to: 'userBudget')
  final categoryBudgets = IsarLinks<CategoryBudget>();
}
