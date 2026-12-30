import 'package:kuber/product/db/schema/user.schema.dart';

abstract interface class UserRepository {
  Future<User?> get(int id);
  Future<User?> findByDeviceId(String deviceId);
  Future<int> save(User user);
}
