import 'package:drift/drift.dart';

import 'base_entity.dart';
import '../tables/users.dart';

/// Created by Balaji Malathi on 4/24/2025 at 15:50.
class Accounts extends Table with BaseEntity {
  IntColumn get userId =>
      integer().nullable().customConstraint('NULL REFERENCES users(id)')();

  IntColumn get type => integer()();

  TextColumn get name => text()();

  TextColumn get icon => text()();

  TextColumn get accountNumber => text().nullable()();

  TextColumn get accountType => text()();

  Int64Column get balance => int64()();
}
