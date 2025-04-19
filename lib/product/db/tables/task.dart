import 'package:drift/drift.dart';

import 'base_entity.dart';
/// Created by Balaji Malathi on 4/18/2025 at 23:13.
class Task extends Table with BaseEntity{
  TextColumn get title => text().withLength(min: 1, max: 100)();
  BoolColumn get completed => boolean().withDefault(Constant(false))();
}
