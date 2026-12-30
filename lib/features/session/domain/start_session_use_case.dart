import 'package:kuber/product/db/schema/user.schema.dart';
import 'package:kuber/features/session/domain/session_repository.dart';
import 'package:kuber/features/session/domain/user_repository.dart';
import 'package:uuid/uuid.dart';

class StartSessionUseCase {
  StartSessionUseCase({
    required UserRepository users,
    required SessionRepository session,
    required Future<String> Function() deviceId,
  }) : _users = users,
       _session = session,
       _deviceId = deviceId;

  final UserRepository _users;
  final SessionRepository _session;
  final Future<String> Function() _deviceId;

  /// Reuses the user stored for this device, or creates an anonymous one.
  Future<int> call() async {
    final deviceId = await _deviceId();
    final existing = await _users.findByDeviceId(deviceId);
    if (existing != null) {
      await _session.start(userId: existing.id, suid: existing.suid.toString());
      return existing.id;
    }

    final suid = const Uuid().v4();
    final now = DateTime.now();
    final user =
        User()
          ..suid = suid
          ..deviceId = deviceId
          ..isAnonymous = true
          ..createdAt = now
          ..updatedAt = now;
    final id = await _users.save(user);
    await _session.start(userId: id, suid: suid);
    return id;
  }
}
