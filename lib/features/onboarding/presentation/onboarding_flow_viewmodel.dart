import 'package:kuber/core/base/base_model.dart';
import 'package:kuber/core/command/command.dart';
import 'package:kuber/core/money/money.dart';
import 'package:kuber/features/budget/domain/budget_period.dart';
import 'package:kuber/features/onboarding/domain/complete_onboarding_use_case.dart';
import 'package:kuber/features/onboarding/domain/money_check.dart';
import 'package:kuber/features/onboarding/domain/money_plan.dart';
import 'package:kuber/features/onboarding/domain/month_story.dart';
import 'package:kuber/features/onboarding/domain/onboarding_draft.dart';
import 'package:kuber/features/onboarding/domain/onboarding_draft_repository.dart';
import 'package:kuber/features/onboarding/domain/quiz_answers.dart';
import 'package:kuber/features/onboarding/domain/quiz_questions.dart';
import 'package:kuber/features/onboarding/domain/starter_categories.dart';
import 'package:kuber/features/profile/domain/reminder_content.dart';
import 'package:kuber/features/profile/domain/schedule_reminder_use_case.dart';
import 'package:kuber/features/session/domain/session_repository.dart';
import 'package:kuber/product/analytics/analytics_event.dart';
import 'package:kuber/product/analytics/analytics_service.dart';
import 'package:kuber/product/db/schema/category.schema.dart';

const _setupSteps = {
  OnboardingStep.accounts,
  OnboardingStep.budget,
  OnboardingStep.firstExpense,
  OnboardingStep.reminder,
};

const _quizSteps = {
  OnboardingStep.persona,
  OnboardingStep.goals,
  OnboardingStep.savingFor,
  OnboardingStep.savingTarget,
  OnboardingStep.tracking,
  OnboardingStep.lastMonth,
  OnboardingStep.triedBefore,
  OnboardingStep.obstacle,
  OnboardingStep.payment,
  OnboardingStep.places,
  OnboardingStep.smallCount,
  OnboardingStep.smallAmount,
  OnboardingStep.budgeting,
  OnboardingStep.overspend,
  OnboardingStep.tightTime,
  OnboardingStep.categories,
  OnboardingStep.focus,
  OnboardingStep.income,
  OnboardingStep.monthStart,
  OnboardingStep.dailyTime,
};

class OnboardingFlowViewModel extends BaseModel {
  OnboardingFlowViewModel({
    required OnboardingDraftRepository drafts,
    required CompleteOnboardingUseCase complete,
    required ScheduleReminderUseCase scheduleReminder,
    required SessionRepository session,
    AnalyticsService? analytics,
  }) : _drafts = drafts,
       _complete = complete,
       _scheduleReminder = scheduleReminder,
       _session = session,
       _analytics = analytics {
    draft = drafts.load();
    enableReminder = bindCommand(
      Command1((time) => guard(() => _enableReminder(time))),
    );
    finish = bindCommand(Command0(() => guard(_finish)));
  }

  final OnboardingDraftRepository _drafts;
  final CompleteOnboardingUseCase _complete;
  final ScheduleReminderUseCase _scheduleReminder;
  final SessionRepository _session;
  final AnalyticsService? _analytics;

  late OnboardingDraft draft;
  var _forward = true;
  var _finished = false;

  late final Command1<void, ({int hour, int minute})> enableReminder;
  late final Command0<void> finish;

  bool get forward => _forward;

  List<Category> get expenseCategories =>
      starterCategoriesFor(draft.areas, draft.persona)
          .where(
            (c) => c.type == CategoryType.debit || c.type == CategoryType.debt,
          )
          .toList();

  /// Null once the budget step is skipped.
  Money? get previewRemaining {
    final budget = draft.budget;
    if (budget == null) return null;
    return budget - (draft.firstExpense?.amount ?? Money.zero);
  }

  /// Worked out the way home does it. Null once the budget step is skipped.
  Money? previewDailyAverage({DateTime? now}) {
    final remaining = previewRemaining;
    final range = budgetPeriodRange(
      draft.budgetPeriod,
      now ?? DateTime.now(),
      monthStartDay: draft.monthStartDay,
    );
    if (remaining == null || range == null) return null;
    return remaining ~/ daysLeft(range.start, range.end);
  }

  /// The real reminder picks one of these at random.
  NotificationContent get reminderExample {
    final reminders = NotificationModel();
    return reminders.notificationMessages[draft.persona]?.firstOrNull ??
        reminders.defaultNotification;
  }

  List<MoneyArea> get weak => weakAreas(draft.quiz);
  MonthStory get monthStory => buildMonthStory(draft.quiz);
  MoneyPlan get plan => buildMoneyPlan(draft.quiz, persona: draft.persona);

  /// The plan's amount for the chosen period.
  Money get suggestedBudget =>
      budgetForPeriod(plan.monthlyBudget, draft.budgetPeriod);

  /// Moves the suggestion to [period]. An amount the user typed is kept.
  void chooseBudgetPeriod(String period) {
    final untouched = draft.budget == suggestedBudget;
    draft.budgetPeriod = period;
    if (untouched) draft.budget = suggestedBudget;
    notifyListeners();
  }

  bool get canSkip => _setupSteps.contains(draft.step);

  bool get canContinue {
    if (draft.step == OnboardingStep.welcome) return true;
    if (draft.step == OnboardingStep.name) {
      return draft.name?.trim().isNotEmpty ?? false;
    }
    if (draft.step == OnboardingStep.budget) {
      return (draft.budget ?? suggestedBudget) > Money.zero;
    }
    if (draft.step == OnboardingStep.firstExpense) {
      return draft.firstExpense != null;
    }
    if (draft.step == OnboardingStep.reminder) return draft.reminder != null;
    if (!_quizSteps.contains(draft.step)) return true;
    return _answered(draft.step);
  }

  bool get showContinue {
    final step = draft.step;
    if (step == OnboardingStep.welcome ||
        step == OnboardingStep.plan ||
        step == OnboardingStep.ready) {
      return false;
    }
    final question = questionFor(step);
    if (question == null) return true;
    return question.multi;
  }

  String? get chapterMessage {
    var previous = previousQuizStep(draft.step);
    if (draft.step == OnboardingStep.budgeting && draft.quiz.smallPerDay == 0) {
      previous = OnboardingStep.smallCount;
    }
    if (draft.step == OnboardingStep.income && draft.areas.length == 1) {
      previous = OnboardingStep.categories;
    }
    if (previous == null) return null;
    return chapterMessageAfter(previous, draft.quiz);
  }

  void edit(void Function(OnboardingDraft draft) change) {
    change(draft);
    notifyListeners();
  }

  /// Returns the id of the new account.
  String addAccount(StarterAccount type) {
    final account = draft.addAccount(type);
    notifyListeners();
    return account.id;
  }

  void editAccount(String id, void Function(DraftAccount account) change) {
    change(draft.accounts.firstWhere((a) => a.id == id));
    notifyListeners();
  }

  void chooseCut(int tenths) {
    draft.quiz.cutTenths = tenths.clamp(0, 5);
    notifyListeners();
  }

  void chooseKeep(Money amount) {
    draft.quiz.keepPerMonth = amount;
    notifyListeners();
  }

  Set<String> get selectedLabels {
    final quiz = draft.quiz;
    return switch (draft.step) {
      OnboardingStep.persona => {if (draft.persona != null) draft.persona!},
      OnboardingStep.goals => draft.goals,
      OnboardingStep.categories => draft.areas,
      OnboardingStep.focus => {if (quiz.focusArea != null) quiz.focusArea!},
      OnboardingStep.savingFor => {
        if (quiz.savingFor != null)
          quizQuestions
              .firstWhere((q) => q.step == OnboardingStep.savingFor)
              .options
              .firstWhere((o) => savingForFrom(o.$1) == quiz.savingFor)
              .$1,
      },
      OnboardingStep.savingTarget => {
        if (quiz.savingTarget != null)
          for (final option
              in questionFor(OnboardingStep.savingTarget)!.options)
            if (savingTargetFrom(option.$1) == quiz.savingTarget) option.$1,
      },
      OnboardingStep.tracking => {
        if (quiz.tracking != null)
          for (final option in questionFor(OnboardingStep.tracking)!.options)
            if (trackingFrom(option.$1) == quiz.tracking) option.$1,
      },
      OnboardingStep.lastMonth => {
        if (quiz.lastMonth != null)
          for (final option in questionFor(OnboardingStep.lastMonth)!.options)
            if (lastMonthFrom(option.$1) == quiz.lastMonth) option.$1,
      },
      OnboardingStep.triedBefore => {
        if (quiz.triedBefore != null)
          for (final option in questionFor(OnboardingStep.triedBefore)!.options)
            if (triedFrom(option.$1) == quiz.triedBefore) option.$1,
      },
      OnboardingStep.obstacle => {
        if (quiz.obstacle != null)
          for (final option in questionFor(OnboardingStep.obstacle)!.options)
            if (obstacleFrom(option.$1) == quiz.obstacle) option.$1,
      },
      OnboardingStep.payment => {
        if (quiz.payment != null)
          for (final option in questionFor(OnboardingStep.payment)!.options)
            if (paymentFrom(option.$1) == quiz.payment) option.$1,
      },
      OnboardingStep.places => {
        if (quiz.places != null)
          for (final option in questionFor(OnboardingStep.places)!.options)
            if (placesFrom(option.$1) == quiz.places) option.$1,
      },
      OnboardingStep.smallCount => {
        if (quiz.smallPerDay != null)
          for (final option in questionFor(OnboardingStep.smallCount)!.options)
            if (smallCountFrom(option.$1) == quiz.smallPerDay) option.$1,
      },
      OnboardingStep.smallAmount => {
        if (quiz.smallAmount != null)
          for (final option in questionFor(OnboardingStep.smallAmount)!.options)
            if (smallAmountFrom(option.$1) == quiz.smallAmount) option.$1,
      },
      OnboardingStep.budgeting => {
        if (quiz.budgeting != null)
          for (final option in questionFor(OnboardingStep.budgeting)!.options)
            if (budgetingFrom(option.$1) == quiz.budgeting) option.$1,
      },
      OnboardingStep.overspend => {
        if (quiz.overspend != null)
          for (final option in questionFor(OnboardingStep.overspend)!.options)
            if (overspendFrom(option.$1) == quiz.overspend) option.$1,
      },
      OnboardingStep.tightTime => {
        if (quiz.tightTime != null)
          for (final option in questionFor(OnboardingStep.tightTime)!.options)
            if (tightFrom(option.$1) == quiz.tightTime) option.$1,
      },
      OnboardingStep.income
          when quiz.incomeAnswered && quiz.incomeFrom == null =>
        {'Prefer not to say'},
      OnboardingStep.income when quiz.incomeFrom != null => {
        for (final option in questionFor(OnboardingStep.income)!.options)
          if (option.$1 != 'Prefer not to say' &&
              incomeFromRange(option.$1) == quiz.incomeFrom)
            option.$1,
      },
      OnboardingStep.monthStart when draft.monthStartAnswered => {
        draft.monthStartDay == 1 ? 'The 1st' : 'Day ${draft.monthStartDay}',
      },
      OnboardingStep.dailyTime => {
        if (quiz.dailyTime != null)
          for (final option in questionFor(OnboardingStep.dailyTime)!.options)
            if (dailyTimeFrom(option.$1) == quiz.dailyTime) option.$1,
      },
      _ => {},
    };
  }

  Future<void> answer(String label) async {
    switch (draft.step) {
      case OnboardingStep.persona:
        draft.persona = label;
      case OnboardingStep.goals:
        draft.goals.contains(label)
            ? draft.goals.remove(label)
            : draft.goals.add(label);
      case OnboardingStep.savingFor:
        draft.quiz.savingFor = savingForFrom(label);
      case OnboardingStep.savingTarget:
        draft.quiz.savingTarget = savingTargetFrom(label);
        draft.quiz.keepPerMonth = null;
      case OnboardingStep.tracking:
        draft.quiz.tracking = trackingFrom(label);
      case OnboardingStep.lastMonth:
        draft.quiz.lastMonth = lastMonthFrom(label);
      case OnboardingStep.triedBefore:
        draft.quiz.triedBefore = triedFrom(label);
      case OnboardingStep.obstacle:
        draft.quiz.obstacle = obstacleFrom(label);
      case OnboardingStep.payment:
        draft.quiz.payment = paymentFrom(label);
      case OnboardingStep.places:
        draft.quiz.places = placesFrom(label);
      case OnboardingStep.smallCount:
        draft.quiz.smallPerDay = smallCountFrom(label);
        if (draft.quiz.smallPerDay == 0) draft.quiz.smallAmount = null;
      case OnboardingStep.smallAmount:
        draft.quiz.smallAmount = smallAmountFrom(label);
      case OnboardingStep.budgeting:
        draft.quiz.budgeting = budgetingFrom(label);
      case OnboardingStep.overspend:
        draft.quiz.overspend = overspendFrom(label);
      case OnboardingStep.tightTime:
        draft.quiz.tightTime = tightFrom(label);
      case OnboardingStep.categories:
        draft.areas.contains(label)
            ? draft.areas.remove(label)
            : draft.areas.add(label);
      case OnboardingStep.focus:
        draft.quiz.focusArea = label;
      case OnboardingStep.income:
        draft.quiz.incomeAnswered = true;
        draft.quiz.incomeFrom =
            label == 'Prefer not to say' ? null : incomeFromRange(label);
      case OnboardingStep.monthStart:
        draft.monthStartDay =
            label == 'The 1st' ? 1 : int.parse(label.split(' ').last);
        draft.monthStartAnswered = true;
      case OnboardingStep.dailyTime:
        draft.quiz.dailyTime = dailyTimeFrom(label);
      default:
        break;
    }
    await _drafts.save(draft);
    notifyListeners();
  }

  void preselectAccounts() {
    draft.accounts = switch (draft.quiz.payment) {
      PaymentHabit.upi => [DraftAccount(StarterAccount.bank)],
      PaymentHabit.cash => [DraftAccount(StarterAccount.cash)],
      PaymentHabit.card => [DraftAccount(StarterAccount.card)],
      PaymentHabit.mix => [
        DraftAccount(StarterAccount.cash),
        DraftAccount(StarterAccount.bank),
      ],
      null => [DraftAccount(StarterAccount.cash)],
    };
    notifyListeners();
  }

  Future<void> next() async {
    if (!canContinue) return;
    _forward = true;
    if (draft.step == OnboardingStep.categories && draft.areas.length == 1) {
      draft.quiz.focusArea = draft.areas.single;
    }
    if (draft.step == OnboardingStep.payment) preselectAccounts();
    // The budget step shows the plan's amount after a skip, so Continue there
    // must save it.
    if (draft.step == OnboardingStep.plan ||
        draft.step == OnboardingStep.budget) {
      draft.budget ??= suggestedBudget;
    }
    if (draft.step == OnboardingStep.name) {
      draft.name = draft.name?.trim();
    }
    final from = draft.step;
    draft.step = _nextStep(draft.step);
    await _drafts.save(draft);
    await _trackStep(from, 'continue');
    notifyListeners();
  }

  Future<void> skip() async {
    if (!canSkip) return;
    _forward = true;
    switch (draft.step) {
      case OnboardingStep.accounts:
        draft.accounts = [DraftAccount(StarterAccount.cash)];
      case OnboardingStep.budget:
        draft.budget = null;
      case OnboardingStep.firstExpense:
        draft.firstExpense = null;
      case OnboardingStep.reminder:
        draft.reminder = null;
      default:
        break;
    }
    final from = draft.step;
    draft.step = _nextStep(draft.step);
    await _drafts.save(draft);
    await _trackStep(from, 'skip');
    notifyListeners();
  }

  Future<void> back() async {
    if (draft.step == OnboardingStep.welcome) return;
    _forward = false;
    final from = draft.step;
    draft.step = _previousStep(draft.step);
    await _drafts.save(draft);
    await _trackStep(from, 'back');
    notifyListeners();
  }

  Future<void> _trackStep(OnboardingStep from, String action) async {
    final analytics = _analytics;
    if (analytics == null) return;
    if (from == OnboardingStep.welcome && action == 'continue') {
      await analytics.track(AnalyticsEvent.onboardingStarted);
    }
    await analytics.track(AnalyticsEvent.onboardingStep, {
      'step': from.name,
      'action': action,
    });
  }

  Future<void> persist() => _drafts.save(draft);

  bool _answered(OnboardingStep step) {
    final quiz = draft.quiz;
    return switch (step) {
      OnboardingStep.persona => draft.persona != null,
      OnboardingStep.goals => draft.goals.isNotEmpty,
      OnboardingStep.savingFor => quiz.savingFor != null,
      OnboardingStep.savingTarget => quiz.savingTarget != null,
      OnboardingStep.tracking => quiz.tracking != null,
      OnboardingStep.lastMonth => quiz.lastMonth != null,
      OnboardingStep.triedBefore => quiz.triedBefore != null,
      OnboardingStep.obstacle => quiz.obstacle != null,
      OnboardingStep.payment => quiz.payment != null,
      OnboardingStep.places => quiz.places != null,
      OnboardingStep.smallCount => quiz.smallPerDay != null,
      OnboardingStep.smallAmount => quiz.smallAmount != null,
      OnboardingStep.budgeting => quiz.budgeting != null,
      OnboardingStep.overspend => quiz.overspend != null,
      OnboardingStep.tightTime => quiz.tightTime != null,
      OnboardingStep.categories => draft.areas.isNotEmpty,
      OnboardingStep.focus => quiz.focusArea != null,
      OnboardingStep.income => quiz.incomeAnswered,
      OnboardingStep.monthStart => draft.monthStartAnswered,
      OnboardingStep.dailyTime => quiz.dailyTime != null,
      _ => true,
    };
  }

  OnboardingStep _nextStep(OnboardingStep step) {
    if (step == OnboardingStep.smallCount && draft.quiz.smallPerDay == 0) {
      return OnboardingStep.budgeting;
    }
    if (step == OnboardingStep.categories && draft.areas.length == 1) {
      return OnboardingStep.income;
    }
    if (step == OnboardingStep.plan && draft.quizOnly) {
      return OnboardingStep.ready;
    }
    final index = OnboardingStep.values.indexOf(step);
    return OnboardingStep.values[(index + 1).clamp(
      0,
      OnboardingStep.values.length - 1,
    )];
  }

  OnboardingStep _previousStep(OnboardingStep step) {
    if (step == OnboardingStep.budgeting && draft.quiz.smallPerDay == 0) {
      return OnboardingStep.smallCount;
    }
    if (step == OnboardingStep.income && draft.areas.length == 1) {
      return OnboardingStep.categories;
    }
    if (step == OnboardingStep.ready && draft.quizOnly) {
      return OnboardingStep.plan;
    }
    final index = OnboardingStep.values.indexOf(step);
    return OnboardingStep.values[(index - 1).clamp(
      0,
      OnboardingStep.values.length - 1,
    )];
  }

  /// Asks for notifications, then moves on. A no counts as a skip, so the
  /// ready page never promises a reminder that cannot arrive.
  Future<void> _enableReminder(({int hour, int minute}) time) async {
    if (!await _scheduleReminder.requestPermission()) return skip();
    draft.reminder = time;
    await next();
  }

  Future<void> _finish() async {
    if (_finished) return;
    if (_session.isLoggedIn && !draft.quizOnly) return;
    final hadFirstExpense = draft.firstExpense != null;
    final hadBudget = draft.budget != null;
    final hadReminder = draft.reminder != null;
    await _complete(draft);
    final analytics = _analytics;
    if (analytics != null && !draft.quizOnly) {
      await analytics.track(AnalyticsEvent.onboardingCompleted, {
        'had_first_expense': hadFirstExpense,
        'had_budget': hadBudget,
        'had_reminder': hadReminder,
      });
      if (hadBudget) {
        await analytics.track(AnalyticsEvent.budgetCreated, {
          'period': draft.budgetPeriod,
          'source': 'onboarding',
        });
      }
      if (hadFirstExpense) {
        await analytics.expenseAdded(source: 'onboarding');
      }
    }
    if (draft.reminder case final time?) {
      try {
        final now = DateTime.now();
        await _scheduleReminder(
          DateTime(now.year, now.month, now.day, time.hour, time.minute),
        );
      } catch (_) {
        // Scheduling must not block home.
      }
    }
    _finished = true;
    await _drafts.clear();
  }
}
