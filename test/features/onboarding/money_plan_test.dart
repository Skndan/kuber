import 'package:flutter_test/flutter_test.dart';
import 'package:kuber/core/cache/local_manager.dart';
import 'package:kuber/features/onboarding/data/prefs_money_plan_repository.dart';
import 'package:kuber/features/onboarding/data/prefs_onboarding_draft_repository.dart';
import 'package:kuber/features/onboarding/domain/money_check.dart';
import 'package:kuber/features/onboarding/domain/money_plan.dart';
import 'package:kuber/features/onboarding/domain/onboarding_draft.dart';
import 'package:kuber/features/onboarding/domain/quiz_answers.dart';
import 'package:kuber/features/profile/domain/delete_local_data_use_case.dart';

import '../../support/fixture.dart';

void main() {
  test('small payments use the low end of the answer', () {
    final quiz =
        QuizAnswers()
          ..smallPerDay = 3
          ..smallAmount = rs(100);
    expect(quiz.smallPerMonth, rs(9000));
    expect(quiz.smallPerYear, rs(109500));
  });

  test('the plan cuts one in five small payments', () {
    final quiz =
        QuizAnswers()
          ..smallPerDay = 3
          ..smallAmount = rs(100)
          ..incomeFrom = rs(30000);
    final plan = buildMoneyPlan(quiz, persona: 'Salaried');
    expect(plan.smallPerDayLimit, rs(240));
    expect(plan.freedPerMonth, rs(1800));
    expect(plan.monthlyBudget, rs(24000));
  });

  test('a chosen cut changes the daily limit and the amount freed', () {
    final quiz =
        QuizAnswers()
          ..smallPerDay = 3
          ..smallAmount = rs(100)
          ..cutTenths = 0;
    expect(buildMoneyPlan(quiz).smallPerDayLimit, rs(300));
    expect(buildMoneyPlan(quiz).freedPerMonth, isNull);

    quiz.cutTenths = 5;
    expect(buildMoneyPlan(quiz).smallPerDayLimit, rs(150));
    expect(buildMoneyPlan(quiz).freedPerMonth, rs(4500));
  });

  test('a chosen monthly amount replaces the quiz target', () {
    final quiz =
        QuizAnswers()
          ..savingTarget = rs(2000)
          ..keepPerMonth = rs(3000);
    expect(buildMoneyPlan(quiz).savingTarget, rs(3000));
  });

  test('cut and keep choices survive saving and loading', () {
    final quiz =
        QuizAnswers()
          ..cutTenths = 4
          ..keepPerMonth = rs(5000);
    final loaded = QuizAnswers.fromJson(quiz.toJson());
    expect(loaded.cutTenths, 4);
    expect(loaded.keepPerMonth, rs(5000));
  });

  test('an old draft loads at a 20% cut', () {
    final loaded = QuizAnswers.fromJson({'savingTarget': rs(2000).paise});
    expect(loaded.cutTenths, 2);
    expect(loaded.keepPerMonth, isNull);
  });

  test('a loaded cut stays within 0 to 5', () {
    expect(QuizAnswers.fromJson({'cutTenths': -1}).cutTenths, 0);
    expect(QuizAnswers.fromJson({'cutTenths': 9}).cutTenths, 5);
  });

  test('missing answers produce no findings or savings claim', () {
    expect(weakAreas(QuizAnswers()), isEmpty);
    expect(buildMoneyPlan(QuizAnswers()).freedPerMonth, isNull);
  });

  test('the money check finds only what the answers show', () {
    final quiz =
        QuizAnswers()
          ..lastMonth = LastMonth.exact
          ..budgeting = Budgeting.none
          ..overspend = Overspend.rightAway
          ..places = Places.one
          ..triedBefore = TriedBefore.quitInWeek;
    expect(weakAreas(quiz), [MoneyArea.planning, MoneyArea.consistency]);
  });

  test('a plan survives saving and loading', () async {
    final f = await Fixture.create();
    final repo = PrefsMoneyPlanRepository(LocalManager.instance);
    final plan = buildMoneyPlan(
      QuizAnswers()
        ..savingFor = SavingFor.trip
        ..savingTarget = rs(2000)
        ..focusArea = 'Food & Dining'
        ..obstacle = Obstacle.forget,
      persona: 'Salaried',
    );
    await repo.save(plan);
    final loaded = repo.load()!;
    expect(loaded.savingFor, SavingFor.trip);
    expect(loaded.savingTarget, rs(2000));
    expect(loaded.focusArea, 'Food & Dining');
    expect(loaded.monthlyBudget, plan.monthlyBudget);
    expect(f.session.userId, isNotEmpty);
  });

  test('Delete my data removes the plan and the draft', () async {
    final f = await Fixture.create();
    final plans = PrefsMoneyPlanRepository(LocalManager.instance);
    final drafts = PrefsOnboardingDraftRepository(LocalManager.instance);
    await plans.save(buildMoneyPlan(QuizAnswers(), persona: 'Student'));
    await drafts.save(OnboardingDraft()..persona = 'Student');
    final delete = DeleteLocalDataUseCase(
      clearDatabase: f.db.clear,
      session: f.session,
      clearOnboarding: () async {
        await plans.clear();
        await drafts.clear();
      },
    );
    await delete();
    expect(plans.load(), isNull);
    expect(drafts.load().persona, isNull);
  });
}
