import 'package:kuber/product/db/schema/user.schema.dart';

abstract interface class UserRepository {
  Future<User?> get(String id);
  Future<User?> findByDeviceId(String deviceId);
  Future<String> save(User user);
}
