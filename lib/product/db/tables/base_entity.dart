import 'dart:convert';

import 'package:drift/drift.dart';

/// Created by Balaji Malathi on 4/18/2025 at 23:14.
mixin BaseEntity on Table {
  IntColumn get id => integer().autoIncrement()();

  BoolColumn get isSynced => boolean().withDefault(const Constant(false))();

  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  DateTimeColumn get updatedAt =>
      dateTime().nullable()(); // manually update when needed
}

// Converter for List<String> stored as JSON string
class StringListConverter extends TypeConverter<List<String>, String> {
  const StringListConverter();

  @override
  List<String> fromSql(String fromDb) {
    final decoded = json.decode(fromDb);
    return List<String>.from(decoded);
  }

  @override
  String toSql(List<String> value) {
    return json.encode(value);
  }
}
