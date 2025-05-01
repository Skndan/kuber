import 'package:isar/isar.dart';
import 'package:kuber/product/db/schema/user.schema.dart';

part 'budget.schema.g.dart';

/// Created by Balaji Malathi on 5/1/2025 at 12:21.
@Collection()
class Budget {
  Id id = Isar.autoIncrement;

  @Index()
  final user = IsarLink<User>();

  @Index()
  String title = '';

  double planned = 0;
  String period = 'monthly';
  int alert = 50;

  bool isSynced = false;
  DateTime createdAt = DateTime.now();
  DateTime? updatedAt;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': user.value?.id, // Assuming you want the userId to be saved
      'title': title,
      'planned': planned,
      'period': period,
      'alert': alert,
      'isSynced': isSynced,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }
}
