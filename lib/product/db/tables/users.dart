import 'package:drift/drift.dart';

import 'base_entity.dart';
/// Created by Balaji Malathi on 4/23/2025 at 12:49.
class Users extends Table with BaseEntity{
  TextColumn get name => text().nullable()();
  TextColumn get deviceId => text().nullable()();
  TextColumn get email => text().nullable()();
  TextColumn get authProvider => text().named('auth_provider').nullable()();
  TextColumn get personaType => text().named('persona_type').nullable()();

  TextColumn get dashboardWidgets => text().map(const StringListConverter()).nullable()();
  TextColumn get bottomNavMenus => text().map(const StringListConverter()).nullable()();
  TextColumn get overflowMenus => text().map(const StringListConverter()).nullable()();
}
