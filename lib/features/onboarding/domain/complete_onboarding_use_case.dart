import 'package:kuber/product/db/schema/category.schema.dart';
import 'package:kuber/features/session/domain/session_repository.dart';
import 'package:kuber/features/session/domain/user_repository.dart';
import 'package:kuber/features/onboarding/domain/question_model.dart';
import 'package:kuber/features/onboarding/domain/dashboard_config.dart';
import 'package:kuber/features/onboarding/domain/starter_categories.dart';

class UserNotFoundException implements Exception {
  const UserNotFoundException();
}

typedef OnboardingResult = ({String persona, List<Category> categories});

class CompleteOnboardingUseCase {
  CompleteOnboardingUseCase({
    required UserRepository users,
    required SessionRepository session,
  }) : _users = users,
       _session = session;

  final UserRepository _users;
  final SessionRepository _session;

  Future<OnboardingResult> call(Map<int, List<String>> answers) async {
    final DashboardConfig config = configureDashboard(answers);
    final user = await _users.get(_session.userId);
    if (user == null) throw const UserNotFoundException();

    user
      ..personaType = config.persona
      ..dashboardWidgets = config.dashboardWidgets
      ..bottomNavMenus = config.bottomNavMenus
      ..overflowMenus = config.overflowMenus;
    await _users.save(user);
    await _session.markLoggedIn();

    return (
      persona: config.persona,
      categories: [
        ...getInitialCategories(config.category ?? []),
        ...getPersonaBasedCategories(config.persona),
      ],
    );
  }
}
