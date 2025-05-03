import 'package:isar/isar.dart';
import 'package:kuber/product/db/schema/user.schema.dart';

import 'categoryBudget.schema.dart';
import 'transaction.schema.dart';

part 'category.schema.g.dart';

/// Created by Balaji Malathi on 5/1/2025 at 12:20.
@Collection()
class Category {
  Id id = Isar.autoIncrement;

  @Index()
  final user = IsarLink<User>();

  String name = '';
  String icon = '';
  int color = 0;

  bool isSynced = false;
  DateTime createdAt = DateTime.now();
  DateTime? updatedAt;

  @Enumerated(EnumType.name)
  CategoryType? type;

  @Backlink(to: 'category')
  final transactions = IsarLinks<Transaction>();

  @Backlink(to: 'category')
  final categoryBudgets = IsarLinks<CategoryBudget>();

  // Convert to Map
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': user.value?.id,
      // Assuming you want to store the user ID, not the entire object
      'name': name,
      'icon': icon,
      'color': color,
      'type': type,
      'isSynced': isSynced,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }

  // Convert to JSON (which is basically a Map)
  Map<String, dynamic> toJson() {
    return toMap(); // JSON is essentially a Map, so we can use toMap here
  }
}


enum CategoryType {
  credit, debit, savings, investment, debt
}
