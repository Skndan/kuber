import 'package:uuid/uuid.dart';

/// A UUIDv7. Time-ordered, and safe to create offline on several devices.
String newId() => const Uuid().v7();
