import 'package:kuber/features/session/domain/session_repository.dart';

class DeleteLocalDataUseCase {
  DeleteLocalDataUseCase({
    required Future<void> Function() clearDatabase,
    required SessionRepository session,
    Future<void> Function()? clearOnboarding,
    Future<void> Function()? clearWidget,
  }) : _clearDatabase = clearDatabase,
       _session = session,
       _clearOnboarding = clearOnboarding,
       _clearWidget = clearWidget;

  final Future<void> Function() _clearDatabase;
  final SessionRepository _session;
  final Future<void> Function()? _clearOnboarding;
  final Future<void> Function()? _clearWidget;

  Future<void> call() async {
    await _clearDatabase();
    await _session.clear();
    await _clearOnboarding?.call();
    await _clearWidget?.call();
  }
}
