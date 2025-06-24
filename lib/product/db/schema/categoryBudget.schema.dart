import 'package:isar/isar.dart';

import 'category.schema.dart';
import 'user.schema.dart';
import 'userBudget.schema.dart';

part 'categoryBudget.schema.g.dart';
/// Created by Balaji Malathi on 5/1/2025 at 12:21.
@Collection()
class CategoryBudget {

  Id id = Isar.autoIncrement;

  @Index()
  final user = IsarLink<User>();

  @Index()
  final category = IsarLink<Category>();

  @Index()
  final userBudget = IsarLink<UserBudget>();

  double planned = 0;
  double spent = 0;

  bool isSynced = false;
  DateTime createdAt = DateTime.now();
  DateTime? updatedAt;

  
  // Convert to Map
    Map<String, dynamic> toMap() {
      return {
        'id': id,
        'userid': user.value!.id,
        'budgetid': userBudget.value!.id,
        'categoryid': category.value!.id,
        'planned': planned,
        'spent': spent,
        'created_at': createdAt.millisecondsSinceEpoch,
        'updated_at': updatedAt?.millisecondsSinceEpoch,
      };
    }

  // Convert to JSON (which is basically a Map)
  Map<String, dynamic> toJson() {
    return toMap(); // JSON is essentially a Map, so we can use toMap here
  }
}
