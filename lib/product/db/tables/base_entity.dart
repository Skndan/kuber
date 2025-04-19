import 'package:drift/drift.dart';

/// Created by Balaji Malathi on 4/18/2025 at 23:14.
mixin BaseEntity on Table {
  IntColumn get id => integer().autoIncrement()();
  BoolColumn get isSynced => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt =>
      dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt =>
      dateTime().nullable()(); // manually update when needed
}
