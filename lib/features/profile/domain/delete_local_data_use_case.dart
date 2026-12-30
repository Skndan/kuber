import 'package:kuber/features/session/domain/session_repository.dart';

class DeleteLocalDataUseCase {
  DeleteLocalDataUseCase({
    required Future<void> Function() clearDatabase,
    required SessionRepository session,
  }) : _clearDatabase = clearDatabase,
       _session = session;

  final Future<void> Function() _clearDatabase;
  final SessionRepository _session;

  Future<void> call() async {
    await _clearDatabase();
    await _session.clear();
  }
}
