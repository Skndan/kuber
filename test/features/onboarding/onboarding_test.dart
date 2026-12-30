import 'package:flutter_test/flutter_test.dart';
import 'package:kuber/core/command/result.dart';
import 'package:kuber/features/onboarding/domain/complete_onboarding_use_case.dart';
import 'package:kuber/features/onboarding/domain/consent_repository.dart';
import 'package:kuber/features/onboarding/presentation/category_collection_viewmodel.dart';
import 'package:kuber/features/onboarding/presentation/consent_viewmodel.dart';
import 'package:kuber/features/onboarding/presentation/question_viewmodel.dart';
import 'package:kuber/product/db/schema/category.schema.dart';

import '../../support/fixture.dart';

class FakeConsent implements ConsentRepository {
  bool? granted;

  @override
  Future<void> setAnalyticsConsent(bool granted) async =>
      this.granted = granted;
}

void main() {
  late Fixture f;
  late CompleteOnboardingUseCase complete;
  const answers = {
    0: ['Student'],
    1: ['Save goals'],
    2: ['Groceries'],
  };

  setUp(() async {
    f = await Fixture.create();
    complete = CompleteOnboardingUseCase(users: f.users, session: f.session);
  });

  test('saves the persona, logs in and returns starter categories', () async {
    final result = await complete(answers);
    final user = (await f.users.get(f.userId))!;
    expect(user.personaType, 'Student');
    expect(user.dashboardWidgets, contains('goalProgress'));
    expect(user.bottomNavMenus, containsAll(['home', 'goals', 'budgeting']));
    expect(f.session.isLoggedIn, isTrue);
    expect(result.persona, 'Student');
    expect(
      result.categories.map((c) => c.name),
      containsAll(['Groceries', 'Pocket Money']),
    );
  });

  test('fails without a stored user', () async {
    await f.session.clear();
    await expectLater(complete(answers), throwsA(isA<UserNotFoundException>()));
    expect(f.session.isLoggedIn, isFalse);
  });

  test('question view model submits the selected answers', () async {
    final model = QuestionViewModel(completeOnboarding: complete);
    addTearDown(model.dispose);
    answers.forEach((step, values) => model.toggleOption(step, values.first));
    await model.submit.execute();
    expect(model.submit.result.valueOrNull?.persona, 'Student');
  });

  test('category collection saves the selection for the user', () async {
    final model = CategoryCollectionViewModel(
      categories: f.categories,
      session: f.session,
    );
    addTearDown(model.dispose);
    await model.save.execute([Category()..name = 'Food']);
    expect(model.save.completed, isTrue);
    expect((await f.categories.getAll(f.userId)).single.name, 'Food');
  });

  test('consent view model stores the choice', () async {
    final consent = FakeConsent();
    final model = ConsentViewModel(consent: consent);
    addTearDown(model.dispose);
    await model.save.execute(true);
    expect(consent.granted, isTrue);
  });
}
