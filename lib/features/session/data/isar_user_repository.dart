import 'package:isar/isar.dart';
import 'package:kuber/product/db/db.dart';
import 'package:kuber/product/db/schema/user.schema.dart';
import 'package:kuber/features/session/domain/user_repository.dart';

class IsarUserRepository implements UserRepository {
  IsarUserRepository(this._db);

  final DatabaseService _db;

  @override
  Future<User?> get(int id) => _db.user.get(id);

  @override
  Future<User?> findByDeviceId(String deviceId) =>
      _db.user.where().deviceIdEqualTo(deviceId).findFirst();

  @override
  Future<int> save(User user) => _db.write(() => _db.user.put(user));
}
