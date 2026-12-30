import 'package:kuber/core/ids/new_id.dart';

class Category {
  String id = newId();
  String name = '';
  String icon = '';
  int color = 0;
  CategoryType? type;
  DateTime createdAt = DateTime.now();
  DateTime? updatedAt;
}

/// Stored by name, so renaming a value needs a migration.
enum CategoryType { credit, debit, savings, investment, debt }
