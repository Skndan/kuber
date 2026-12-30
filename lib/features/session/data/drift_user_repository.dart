import 'package:drift/drift.dart';
import 'package:kuber/features/session/domain/user_repository.dart';
import 'package:kuber/product/db/app_database.dart';
import 'package:kuber/product/db/mappers.dart';
import 'package:kuber/product/db/schema/user.schema.dart';

class DriftUserRepository implements UserRepository {
  DriftUserRepository(this._db);

  final AppDatabase _db;

  @override
  Future<User?> get(String id) async =>
      (await (_db.select(_db.users)..where(
            (t) => t.id.equals(id) & t.deletedAt.isNull(),
          )).getSingleOrNull())
          ?.toModel();

  @override
  Future<User?> findByDeviceId(String deviceId) async =>
      (await (_db.select(_db.users)
                ..where(
                  (t) => t.deviceId.equals(deviceId) & t.deletedAt.isNull(),
                )
                ..orderBy([(t) => OrderingTerm(expression: t.createdAt)])
                ..limit(1))
              .getSingleOrNull())
          ?.toModel();

  @override
  Future<String> save(User user) async {
    await _db.into(_db.users).insertOnConflictUpdate(user.toRow());
    return user.id;
  }
}
