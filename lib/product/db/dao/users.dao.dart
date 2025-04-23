import 'package:drift/drift.dart';
import 'package:kuber/product/db/db.dart';

import '../tables/users.dart';

part 'users.dao.g.dart';

/// Created by Balaji Malathi on 4/23/2025 at 12:54.
@DriftAccessor(tables: [Users])
class UsersDao extends DatabaseAccessor<AppDatabase> with _$UsersDaoMixin {
  UsersDao(super.db);

  Future<int> insertUser(UsersCompanion newUser) => into(users).insert(newUser);
  Future<List<User>> getAllUsers() => select(users).get();
  Future<User?> findByDeviceId(String deviceId) {
    return (select(users)..where((t) => t.deviceId.equals(deviceId))).getSingleOrNull();
  }
  Stream<List<User>> watchAllUsers() => select(users).watch();
  Future deleteUser(int id) => (delete(users)..where((t) => t.id.equals(id))).go();
}
