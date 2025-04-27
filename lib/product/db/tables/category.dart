import 'package:drift/drift.dart';

import 'base_entity.dart';
import '../tables/users.dart';

/// Created by Balaji Malathi on 4/23/2025 at 12:46.
class Category extends Table with BaseEntity{
  IntColumn get userId => integer().nullable().customConstraint('NULL REFERENCES users(id)')();
  TextColumn get name => text()();
  TextColumn get icon => text()();
  IntColumn get color => integer()();
}
