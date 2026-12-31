import 'package:kuber/core/base/base_model.dart';
import 'package:kuber/core/command/command.dart';
import 'package:kuber/core/money/money.dart';
import 'package:kuber/features/onboarding/domain/complete_onboarding_use_case.dart';
import 'package:kuber/features/onboarding/domain/cost_of_waiting.dart';
import 'package:kuber/features/onboarding/domain/money_check.dart';
import 'package:kuber/features/onboarding/domain/money_plan.dart';
import 'package:kuber/features/onboarding/domain/onboarding_draft.dart';
import 'package:kuber/features/onboarding/domain/onboarding_draft_repository.dart';
import 'package:kuber/features/onboarding/domain/quiz_answers.dart';
import 'package:kuber/features/onboarding/domain/quiz_questions.dart';
import 'package:kuber/features/onboarding/domain/starter_categories.dart';
import 'package:kuber/features/profile/domain/schedule_reminder_use_case.dart';
import 'package:kuber/features/session/domain/session_repository.dart';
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
  }) : _drafts = drafts,
       _complete = complete,
       _scheduleReminder = scheduleReminder,
       _session = session {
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

  late OnboardingDraft draft;
  var _forward = true;
  var _finished = false;

  late final Command1<void, ({int hour, int minute})> enableReminder;
  late final Command0<void> finish;

  bool get forward => _forward;

  List<Category> get expenseCategories =>
      starterCategoriesFor(draft.areas, draft.persona)
          .where(
            (c) =>
                c.type == CategoryType.debit || c.type == CategoryType.debt,
          )
          .toList();

  Money? get previewRemaining {
    final budget = draft.monthlyBudget ?? plan.monthlyBudget;
    final spent = draft.firstExpense?.amount ?? Money.zero;
    return budget - spent;
  }

  List<MoneyArea> get weak => weakAreas(draft.quiz);
  List<CostCard> get costs => costCards(draft.quiz);
  bool get showsPositiveCost => showsPositiveCostCards(draft.quiz);
  MoneyPlan get plan => buildMoneyPlan(draft.quiz, persona: draft.persona);

  bool get canSkip => _setupSteps.contains(draft.step);

  bool get canContinue {
    if (draft.step == OnboardingStep.welcome) return true;
    if (!_quizSteps.contains(draft.step)) return true;
    return _answered(draft.step);
  }

  void edit(void Function(OnboardingDraft draft) change) {
    change(draft);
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
      OnboardingStep.income when quiz.incomeAnswered && quiz.incomeFrom == null =>
        {'Prefer not to say'},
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
        draft.monthStartDay = label == 'The 1st' ? 1 : draft.monthStartDay;
        draft.monthStartAnswered = true;
      case OnboardingStep.dailyTime:
        draft.quiz.dailyTime = dailyTimeFrom(label);
      default:
        break;
    }
    await _drafts.save(draft);
    notifyListeners();
    final question = questionFor(draft.step);
    if (question != null && !question.multi && canContinue) {
      await next();
    }
  }

  void preselectAccounts() {
    draft.accounts = switch (draft.quiz.payment) {
      PaymentHabit.upi => {StarterAccount.bank: Money.zero},
      PaymentHabit.cash => {StarterAccount.cash: Money.zero},
      PaymentHabit.card => {StarterAccount.card: Money.zero},
      PaymentHabit.mix => {
        StarterAccount.cash: Money.zero,
        StarterAccount.bank: Money.zero,
      },
      null => {StarterAccount.cash: Money.zero},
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
    if (draft.step == OnboardingStep.plan && draft.monthlyBudget == null) {
      draft.monthlyBudget = plan.monthlyBudget;
    }
    draft.step = _nextStep(draft.step);
    await _drafts.save(draft);
    notifyListeners();
  }

  Future<void> skip() async {
    if (!canSkip) return;
    _forward = true;
    switch (draft.step) {
      case OnboardingStep.accounts:
        draft.accounts = {StarterAccount.cash: Money.zero};
      case OnboardingStep.budget:
        draft.monthlyBudget = null;
      case OnboardingStep.firstExpense:
        draft.firstExpense = null;
      case OnboardingStep.reminder:
        draft.reminder = null;
      default:
        break;
    }
    draft.step = _nextStep(draft.step);
    await _drafts.save(draft);
    notifyListeners();
  }

  Future<void> back() async {
    if (draft.step == OnboardingStep.welcome) return;
    _forward = false;
    draft.step = _previousStep(draft.step);
    await _drafts.save(draft);
    notifyListeners();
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

  Future<void> _enableReminder(({int hour, int minute}) time) async {
    draft.reminder = time;
    await _drafts.save(draft);
  }

  Future<void> _finish() async {
    if (_finished) return;
    if (_session.isLoggedIn && !draft.quizOnly) return;
    await _complete(draft);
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

bool showsPositiveCostCards(QuizAnswers quiz) => showsPositiveCost(quiz);
