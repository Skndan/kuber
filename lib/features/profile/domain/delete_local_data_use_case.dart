import 'package:kuber/features/session/domain/session_repository.dart';

class DeleteLocalDataUseCase {
  DeleteLocalDataUseCase({
    required Future<void> Function() clearDatabase,
    required SessionRepository session,
    Future<void> Function()? clearOnboarding,
  }) : _clearDatabase = clearDatabase,
       _session = session,
       _clearOnboarding = clearOnboarding;

  final Future<void> Function() _clearDatabase;
  final SessionRepository _session;
  final Future<void> Function()? _clearOnboarding;

  Future<void> call() async {
    await _clearDatabase();
    await _session.clear();
    await _clearOnboarding?.call();
  }
}
