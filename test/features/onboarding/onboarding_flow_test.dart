import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kuber/core/cache/local_manager.dart';
import 'package:kuber/features/onboarding/data/prefs_money_plan_repository.dart';
import 'package:kuber/features/onboarding/data/prefs_onboarding_draft_repository.dart';
import 'package:kuber/features/onboarding/domain/complete_onboarding_use_case.dart';
import 'package:kuber/features/onboarding/domain/money_check.dart';
import 'package:kuber/features/onboarding/domain/onboarding_draft.dart';
import 'package:kuber/features/onboarding/domain/quiz_answers.dart';
import 'package:kuber/features/onboarding/presentation/onboarding_flow_view.dart';
import 'package:kuber/features/onboarding/presentation/onboarding_flow_viewmodel.dart';
import 'package:kuber/features/profile/domain/schedule_reminder_use_case.dart';
import 'package:kuber/product/theme/material_theme.dart';
import 'package:provider/provider.dart';

import '../../support/fixture.dart';

class FakeScheduler implements ReminderScheduler {
  FakeScheduler({this.granted = true});

  final bool granted;

  @override
  Future<bool> requestPermission() async => granted;

  @override
  Future<bool> hasPermission() async => granted;

  @override
  Future<void> scheduleDaily({
    required DateTime time,
    required String title,
    required String body,
    bool confirm = true,
  }) async {}

  @override
  Future<void> showNow({required String title, required String body}) async {}

  @override
  Future<void> cancel() async {}
}

OnboardingFlowViewModel _model(
  Fixture f, {
  PrefsOnboardingDraftRepository? drafts,
  CompleteOnboardingUseCase? complete,
  bool notificationsAllowed = true,
}) {
  final repo = drafts ?? PrefsOnboardingDraftRepository(LocalManager.instance);
  return OnboardingFlowViewModel(
    drafts: repo,
    complete:
        complete ??
        CompleteOnboardingUseCase(
          users: f.users,
          session: f.session,
          categories: f.categories,
          accounts: f.accounts,
          settings: f.settings,
          saveBudget: f.saveBudget,
          createTransactions: f.createTransactions,
          drafts: repo,
          plans: PrefsMoneyPlanRepository(LocalManager.instance),
          runInTransaction: f.db.transaction,
        ),
    scheduleReminder: ScheduleReminderUseCase(
      settings: f.settings,
      users: f.users,
      session: f.session,
      scheduler: FakeScheduler(granted: notificationsAllowed),
    ),
    session: f.session,
  );
}

void main() {
  late Fixture f;
  late OnboardingFlowViewModel model;

  setUp(() async {
    f = await Fixture.create();
    await f.session.clear();
    await f.session.start(userId: f.userId, suid: 'suid-1');
    model = _model(f);
    addTearDown(model.dispose);
  });

  test('next, back and skip move through the journey', () async {
    expect(model.draft.step, OnboardingStep.welcome);
    await model.next();
    expect(model.draft.step, OnboardingStep.name);
    model.edit((d) => d.name = 'Balaji');
    await model.next();
    expect(model.draft.step, OnboardingStep.persona);
    await model.back();
    expect(model.draft.step, OnboardingStep.name);
    await model.back();
    expect(model.draft.step, OnboardingStep.welcome);
  });

  test('an unanswered question cannot be passed and offers no Skip', () async {
    await model.next();
    expect(model.draft.step, OnboardingStep.name);
    expect(model.canContinue, isFalse);
    expect(model.canSkip, isFalse);
    await model.next();
    expect(model.draft.step, OnboardingStep.name);

    model.edit((d) => d.name = '   ');
    expect(model.canContinue, isFalse);

    model.edit((d) => d.name = 'Balaji');
    expect(model.canContinue, isTrue);
    await model.next();
    expect(model.draft.step, OnboardingStep.persona);
    expect(model.canContinue, isFalse);
    expect(model.canSkip, isFalse);
    await model.next();
    expect(model.draft.step, OnboardingStep.persona);
  });

  test('a blank name is not saved when Continue is tapped', () async {
    model.edit((d) {
      d.step = OnboardingStep.name;
      d.name = '  Balaji  ';
    });
    await model.next();
    expect(model.draft.name, 'Balaji');
  });

  test('Prefer not to say counts as an answer', () async {
    model.edit((d) {
      d.step = OnboardingStep.income;
      d.quiz.incomeAnswered = true;
      d.quiz.incomeFrom = null;
    });
    expect(model.canContinue, isTrue);
  });

  test('None passes over the amount question', () async {
    model.edit((d) {
      d.step = OnboardingStep.smallCount;
      d.quiz.smallPerDay = 0;
    });
    await model.next();
    expect(model.draft.step, OnboardingStep.budgeting);
  });

  test('one picked area fills in the focus', () async {
    model.edit((d) {
      d.step = OnboardingStep.categories;
      d.areas = {'Groceries'};
    });
    await model.next();
    expect(model.draft.quiz.focusArea, 'Groceries');
    expect(model.draft.step, OnboardingStep.income);
  });

  test('the payment answer preselects accounts', () {
    model.edit((d) => d.quiz.payment = PaymentHabit.upi);
    model.preselectAccounts();
    expect(model.draft.accounts.map((a) => a.type), [StarterAccount.bank]);

    model.edit((d) => d.quiz.payment = PaymentHabit.mix);
    model.preselectAccounts();
    expect(
      model.draft.accounts.map((a) => a.type),
      [StarterAccount.cash, StarterAccount.bank],
    );
  });

  test('a chosen cut reaches the plan', () {
    model.edit((d) {
      d.quiz
        ..smallPerDay = 3
        ..smallAmount = rs(100);
    });
    model.chooseCut(4);
    expect(model.plan.smallPerDayLimit, rs(180));
    expect(model.plan.freedPerMonth, rs(3600));
  });

  test('a chosen monthly amount reaches the plan', () {
    model.edit((d) => d.quiz.savingTarget = rs(2000));
    model.chooseKeep(rs(3000));
    expect(model.plan.savingTarget, rs(3000));
  });

  test('answering the saving target again clears a chosen amount', () async {
    model.edit((d) {
      d.step = OnboardingStep.savingTarget;
      d.quiz
        ..savingTarget = rs(2000)
        ..keepPerMonth = rs(3000);
    });
    await model.answer('₹1,000');
    expect(model.draft.quiz.savingTarget, rs(1000));
    expect(model.draft.quiz.keepPerMonth, isNull);
    expect(model.plan.savingTarget, rs(1000));
  });

  test('ending a drag saves the choice', () async {
    final drafts = PrefsOnboardingDraftRepository(LocalManager.instance);
    model.edit((d) {
      d.quiz
        ..smallPerDay = 3
        ..smallAmount = rs(100);
    });
    model.chooseCut(5);
    await model.persist();
    final resumed = _model(f, drafts: drafts);
    addTearDown(resumed.dispose);
    expect(resumed.draft.quiz.cutTenths, 5);
  });

  test('changing an answer updates the money check and plan', () {
    model.edit((d) => d.quiz.budgeting = Budgeting.none);
    expect(model.weak, contains(MoneyArea.planning));
    model.edit((d) {
      d.quiz
        ..budgeting = Budgeting.written
        ..incomeFrom = rs(30000)
        ..incomeAnswered = true;
    });
    expect(model.weak, isNot(contains(MoneyArea.planning)));
    expect(model.plan.monthlyBudget, rs(24000));
  });

  test('resume starts from the saved step', () async {
    final drafts = PrefsOnboardingDraftRepository(LocalManager.instance);
    await drafts.save(OnboardingDraft()..step = OnboardingStep.cost);
    final resumed = _model(f, drafts: drafts);
    addTearDown(resumed.dispose);
    expect(resumed.draft.step, OnboardingStep.cost);
  });

  test('a failed finish keeps the draft and can be retried', () async {
    await f.session.clear();
    model.edit((d) {
      d.step = OnboardingStep.ready;
      d.persona = 'Student';
    });
    await model.finish.execute();
    expect(model.finish.error, isTrue);
    expect(model.draft.persona, 'Student');

    await f.session.start(userId: f.userId, suid: 'suid-1');
    await model.finish.execute();
    expect(model.finish.completed, isTrue);
    expect(f.session.isLoggedIn, isTrue);
  });

  test('tapping Finish twice creates one set of data', () async {
    model.edit((d) {
      d.persona = 'Student';
      d.areas = {'Groceries'};
      d.budget = rs(8000);
    });
    await model.finish.execute();
    await model.finish.execute();
    expect(await f.accounts.getAll(f.userId), hasLength(1));
    expect(await f.categories.getAll(f.userId), isNotEmpty);
    final first = (await f.categories.getAll(f.userId)).length;
    await model.finish.execute();
    expect(await f.categories.getAll(f.userId), hasLength(first));
  });

  test('Skip is offered only on setup steps', () {
    model.edit((d) => d.step = OnboardingStep.accounts);
    expect(model.canSkip, isTrue);
    model.edit((d) => d.step = OnboardingStep.plan);
    expect(model.canSkip, isFalse);
  });

  test('going back restores income and month start answers', () async {
    model.edit((d) {
      d.step = OnboardingStep.income;
    });
    await model.answer('₹30,000–₹50,000');
    expect(model.selectedLabels, {'₹30,000–₹50,000'});
    model.edit((d) => d.step = OnboardingStep.monthStart);
    await model.answer('Day 7');
    expect(model.draft.monthStartDay, 7);
    expect(model.selectedLabels, {'Day 7'});
    await model.back();
    expect(model.draft.step, OnboardingStep.income);
    expect(model.selectedLabels, {'₹30,000–₹50,000'});
  });

  test('chapter notes appear after a chapter and skip untrue lines', () {
    model.edit((d) {
      d.step = OnboardingStep.tracking;
      d.quiz.savingTarget = rs(2000);
    });
    expect(
      model.chapterMessage,
      'A clear target makes the rest of the plan easier.',
    );

    model.edit((d) {
      d.step = OnboardingStep.payment;
      d.quiz.triedBefore = TriedBefore.never;
      d.quiz.obstacle = Obstacle.forget;
    });
    expect(model.chapterMessage, isNull);

    model.edit((d) => d.quiz.triedBefore = TriedBefore.quitInWeek);
    expect(
      model.chapterMessage,
      "You've tried before and stopped. We'll keep this to one log a day.",
    );
  });

  test('Remind me stays off until a time is picked', () {
    model.edit((d) => d.step = OnboardingStep.reminder);
    expect(model.canContinue, isFalse);
    model.edit((d) => d.reminder = (hour: 19, minute: 0));
    expect(model.canContinue, isTrue);
  });

  test('allowing notifications keeps the reminder and moves on', () async {
    model.edit((d) => d.step = OnboardingStep.reminder);
    await model.enableReminder.execute((hour: 19, minute: 0));
    expect(model.draft.reminder, (hour: 19, minute: 0));
    expect(model.draft.step, OnboardingStep.ready);
  });

  test('refusing notifications drops the reminder and moves on', () async {
    final refused = _model(f, notificationsAllowed: false);
    addTearDown(refused.dispose);
    refused.edit((d) {
      d.step = OnboardingStep.reminder;
      d.reminder = (hour: 19, minute: 0);
    });
    await refused.enableReminder.execute((hour: 19, minute: 0));
    expect(refused.draft.reminder, isNull);
    expect(refused.draft.step, OnboardingStep.ready);
  });

  test('the daily average matches what home will show', () {
    model.edit((d) {
      d.monthStartDay = 5;
      d.budget = rs(8000);
      d.firstExpense = (
        amount: rs(240),
        category: 'Groceries',
        account: 'cash',
        at: DateTime(2027, 1, 10),
      );
    });
    // 5 Jan to 4 Feb is 31 days, and 5 Feb to 4 Mar is 28.
    expect(
      model.previewDailyAverage(now: DateTime(2027, 1, 10)),
      rs(7760) ~/ 31,
    );
    expect(
      model.previewDailyAverage(now: DateTime(2027, 2, 10)),
      rs(7760) ~/ 28,
    );

    model.edit((d) => d.budget = null);
    expect(model.previewDailyAverage(), isNull);
  });

  test('the suggestion follows the period until an amount is typed', () {
    model.edit((d) => d.budget = model.suggestedBudget);
    expect(model.suggestedBudget, rs(20000));

    model.chooseBudgetPeriod('daily');
    expect(model.draft.budget, rs(670));
    expect(model.previewDailyAverage(), rs(670));

    model.edit((d) => d.budget = rs(500));
    model.chooseBudgetPeriod('weekly');
    expect(model.draft.budget, rs(500));
    expect(model.suggestedBudget, rs(4670));
  });

  test('a skipped budget shows nothing left, and Continue brings it back', () async {
    model.edit((d) {
      d.step = OnboardingStep.budget;
      d.budget = rs(8000);
    });
    await model.skip();
    expect(model.previewRemaining, isNull);

    await model.back();
    await model.next();
    expect(model.draft.budget, model.plan.monthlyBudget);
    expect(model.previewRemaining, model.plan.monthlyBudget);
  });

  test('budget and first expense need an amount to continue', () {
    model.edit((d) {
      d.step = OnboardingStep.budget;
      d.budget = rs(0);
    });
    expect(model.canContinue, isFalse);
    model.edit((d) => d.budget = rs(8000));
    expect(model.canContinue, isTrue);

    model.edit((d) => d.step = OnboardingStep.firstExpense);
    expect(model.canContinue, isFalse);
    model.edit(
      (d) =>
          d.firstExpense = (
            amount: rs(240),
            category: 'Groceries',
            account: 'cash',
            at: DateTime(2027),
          ),
    );
    expect(model.canContinue, isTrue);
  });

  testWidgets('Continue hides while an account amount is typed', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    model.edit((d) => d.step = OnboardingStep.accounts);
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: model,
        child: MaterialApp(
          theme: MaterialTheme().light(),
          home: const OnboardingFlowView(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Continue'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.byType(TextField),
      100,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.byType(TextField));
    await tester.pumpAndSettle();
    expect(find.text('Continue'), findsNothing);

    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(find.text('Continue'), findsOneWidget);
  });
}
