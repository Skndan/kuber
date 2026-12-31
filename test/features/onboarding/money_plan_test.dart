import 'package:flutter_test/flutter_test.dart';
import 'package:kuber/core/cache/local_manager.dart';
import 'package:kuber/features/onboarding/data/prefs_money_plan_repository.dart';
import 'package:kuber/features/onboarding/data/prefs_onboarding_draft_repository.dart';
import 'package:kuber/features/onboarding/domain/cost_of_waiting.dart';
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

  test('missing answers produce no findings, cost cards or savings claim', () {
    expect(weakAreas(QuizAnswers()), isEmpty);
    expect(costCards(QuizAnswers()), isEmpty);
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

  test('cost cards stay at most three, in the listed order', () {
    final quiz =
        QuizAnswers()
          ..smallPerDay = 3
          ..smallAmount = rs(100)
          ..lastMonth = LastMonth.unknown
          ..tightTime = TightTime.lastWeek
          ..tracking = TrackingHabit.bankSms;
    expect(costCards(quiz).map((c) => c.kind), [
      CostKind.smallPayments,
      CostKind.unknownLastMonth,
      CostKind.tight,
    ]);
  });

  test('exact tracking and never tight gets the positive version', () {
    final quiz =
        QuizAnswers()
          ..lastMonth = LastMonth.exact
          ..tightTime = TightTime.never
          ..tracking = TrackingHabit.notes;
    expect(costCards(quiz), isEmpty);
    expect(showsPositiveCost(quiz), isTrue);
  });

  test('the SMS card appears only for people who rely on SMS', () {
    expect(
      costCards(QuizAnswers()..tracking = TrackingHabit.bankSms).single.kind,
      CostKind.sms,
    );
    expect(
      costCards(QuizAnswers()..tracking = TrackingHabit.memory),
      isEmpty,
    );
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
