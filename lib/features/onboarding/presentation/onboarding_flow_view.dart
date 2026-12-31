import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:kuber/app/router/routes.dart';
import 'package:kuber/core/base/base_state.dart';
import 'package:kuber/core/money/money.dart';
import 'package:kuber/features/onboarding/domain/onboarding_draft.dart';
import 'package:kuber/features/onboarding/domain/quiz_questions.dart';
import 'package:kuber/features/onboarding/presentation/onboarding_flow_viewmodel.dart';
import 'package:kuber/features/onboarding/presentation/steps/accounts_step.dart';
import 'package:kuber/features/onboarding/presentation/steps/budget_step.dart';
import 'package:kuber/features/onboarding/presentation/steps/cost_step.dart';
import 'package:kuber/features/onboarding/presentation/steps/first_expense_step.dart';
import 'package:kuber/features/onboarding/presentation/steps/money_check_step.dart';
import 'package:kuber/features/onboarding/presentation/steps/plan_step.dart';
import 'package:kuber/features/onboarding/presentation/steps/question_step.dart';
import 'package:kuber/features/onboarding/presentation/steps/ready_step.dart';
import 'package:kuber/features/onboarding/presentation/steps/reminder_step.dart';
import 'package:kuber/features/onboarding/presentation/steps/welcome_step.dart';
import 'package:kuber/features/onboarding/presentation/widgets/home_preview_card.dart';
import 'package:kuber/product/components/motion/journey_progress.dart';
import 'package:kuber/product/components/motion/step_transition.dart';

class OnboardingFlowView extends StatefulWidget {
  const OnboardingFlowView({super.key});

  @override
  State<OnboardingFlowView> createState() => _OnboardingFlowViewState();
}

class _OnboardingFlowViewState
    extends BaseState<OnboardingFlowView, OnboardingFlowViewModel> {
  double get _chapterProgress {
    const chapters = <List<OnboardingStep>>[
      [
        OnboardingStep.persona,
        OnboardingStep.goals,
        OnboardingStep.savingFor,
        OnboardingStep.savingTarget,
      ],
      [
        OnboardingStep.tracking,
        OnboardingStep.lastMonth,
        OnboardingStep.triedBefore,
        OnboardingStep.obstacle,
      ],
      [
        OnboardingStep.payment,
        OnboardingStep.places,
        OnboardingStep.smallCount,
        OnboardingStep.smallAmount,
        OnboardingStep.budgeting,
        OnboardingStep.overspend,
        OnboardingStep.tightTime,
      ],
      [
        OnboardingStep.categories,
        OnboardingStep.focus,
        OnboardingStep.income,
        OnboardingStep.monthStart,
        OnboardingStep.dailyTime,
        OnboardingStep.moneyCheck,
        OnboardingStep.cost,
        OnboardingStep.plan,
      ],
      [
        OnboardingStep.accounts,
        OnboardingStep.budget,
        OnboardingStep.firstExpense,
        OnboardingStep.reminder,
        OnboardingStep.ready,
      ],
    ];
    final steps = chapters[_chapter.clamp(0, chapters.length - 1)];
    final index = steps.indexOf(model.draft.step);
    if (index < 0) return 0.15;
    return ((index + 1) / steps.length).clamp(0.0, 1.0);
  }

  int get _chapter => switch (model.draft.step) {
    OnboardingStep.welcome ||
    OnboardingStep.persona ||
    OnboardingStep.goals ||
    OnboardingStep.savingFor ||
    OnboardingStep.savingTarget => 0,
    OnboardingStep.tracking ||
    OnboardingStep.lastMonth ||
    OnboardingStep.triedBefore ||
    OnboardingStep.obstacle => 1,
    OnboardingStep.payment ||
    OnboardingStep.places ||
    OnboardingStep.smallCount ||
    OnboardingStep.smallAmount ||
    OnboardingStep.budgeting ||
    OnboardingStep.overspend ||
    OnboardingStep.tightTime => 2,
    OnboardingStep.categories ||
    OnboardingStep.focus ||
    OnboardingStep.income ||
    OnboardingStep.monthStart ||
    OnboardingStep.dailyTime ||
    OnboardingStep.moneyCheck ||
    OnboardingStep.cost ||
    OnboardingStep.plan => 3,
    _ => 4,
  };

  Future<void> _continue() async {
    if (model.draft.step == OnboardingStep.ready) {
      await model.finish.execute();
      if (!mounted) return;
      if (model.finish.completed || model.draft.quizOnly) {
        context.go(Routes.home);
      }
      return;
    }
    if (model.draft.step == OnboardingStep.plan && model.draft.quizOnly) {
      await model.finish.execute();
      if (mounted && model.finish.completed) context.go(Routes.home);
      return;
    }
    await model.next();
  }

  Set<String> _selected(QuizQuestion question) {
    final quiz = model.draft.quiz;
    return switch (question.step) {
      OnboardingStep.persona => {
        if (model.draft.persona != null) model.draft.persona!,
      },
      OnboardingStep.goals => model.draft.goals,
      OnboardingStep.savingFor => {
        for (final option in question.options)
          if (savingForFrom(option.$1) == quiz.savingFor) option.$1,
      },
      OnboardingStep.savingTarget => {
        for (final option in question.options)
          if (savingTargetFrom(option.$1) == quiz.savingTarget) option.$1,
      },
      OnboardingStep.tracking => {
        for (final option in question.options)
          if (trackingFrom(option.$1) == quiz.tracking) option.$1,
      },
      OnboardingStep.lastMonth => {
        for (final option in question.options)
          if (lastMonthFrom(option.$1) == quiz.lastMonth) option.$1,
      },
      OnboardingStep.triedBefore => {
        for (final option in question.options)
          if (triedFrom(option.$1) == quiz.triedBefore) option.$1,
      },
      OnboardingStep.obstacle => {
        for (final option in question.options)
          if (obstacleFrom(option.$1) == quiz.obstacle) option.$1,
      },
      OnboardingStep.payment => {
        for (final option in question.options)
          if (paymentFrom(option.$1) == quiz.payment) option.$1,
      },
      OnboardingStep.places => {
        for (final option in question.options)
          if (placesFrom(option.$1) == quiz.places) option.$1,
      },
      OnboardingStep.smallCount => {
        for (final option in question.options)
          if (smallCountFrom(option.$1) == quiz.smallPerDay) option.$1,
      },
      OnboardingStep.smallAmount => {
        for (final option in question.options)
          if (smallAmountFrom(option.$1) == quiz.smallAmount) option.$1,
      },
      OnboardingStep.budgeting => {
        for (final option in question.options)
          if (budgetingFrom(option.$1) == quiz.budgeting) option.$1,
      },
      OnboardingStep.overspend => {
        for (final option in question.options)
          if (overspendFrom(option.$1) == quiz.overspend) option.$1,
      },
      OnboardingStep.tightTime => {
        for (final option in question.options)
          if (tightFrom(option.$1) == quiz.tightTime) option.$1,
      },
      OnboardingStep.categories => model.draft.areas,
      OnboardingStep.focus => {if (quiz.focusArea != null) quiz.focusArea!},
      OnboardingStep.income => {
        if (quiz.incomeAnswered && quiz.incomeFrom == null) 'Prefer not to say',
      },
      OnboardingStep.dailyTime => {
        for (final option in question.options)
          if (dailyTimeFrom(option.$1) == quiz.dailyTime) option.$1,
      },
      _ => {},
    };
  }

  Widget _body() {
    final step = model.draft.step;
    final question = questionFor(step);
    if (step == OnboardingStep.welcome) {
      return WelcomeStep(onStart: model.next);
    }
    if (question != null) {
      var options = question.options;
      if (step == OnboardingStep.focus) {
        options = [for (final area in model.draft.areas) (area, '🎯')];
      }
      if (step == OnboardingStep.monthStart) {
        options = [
          ('The 1st', '1️⃣'),
          for (final day in [5, 7, 10, 15, 25, 28]) ('Day $day', '📅'),
        ];
      }
      return QuestionStep(
        question: question.prompt,
        options: options,
        selected: _selected(question),
        multi: question.multi,
        onSelect: (label) async {
          if (step == OnboardingStep.monthStart) {
            model.edit((d) {
              d.monthStartDay =
                  label == 'The 1st' ? 1 : int.parse(label.split(' ').last);
              d.monthStartAnswered = true;
            });
            await model.persist();
            await model.next();
            return;
          }
          await model.answer(label);
        },
      );
    }
    return switch (step) {
      OnboardingStep.moneyCheck => MoneyCheckStep(
        weak: model.weak,
        tracking: model.draft.quiz.tracking,
      ),
      OnboardingStep.cost => CostStep(
        cards: model.costs,
        positive: model.showsPositiveCost,
        plan: model.plan,
        savingFor: model.draft.quiz.savingFor,
      ),
      OnboardingStep.plan => PlanStep(plan: model.plan, onStart: _continue),
      OnboardingStep.accounts => AccountsStep(
        accounts: model.draft.accounts,
        onToggle: (type) {
          model.edit((d) {
            if (d.accounts.containsKey(type)) {
              d.accounts.remove(type);
            } else {
              d.accounts[type] = Money.zero;
            }
          });
        },
        onAmount:
            (type, amount) => model.edit((d) => d.accounts[type] = amount),
      ),
      OnboardingStep.budget => BudgetStep(
        amount: model.draft.monthlyBudget ?? model.plan.monthlyBudget,
        onChanged: (amount) => model.edit((d) => d.monthlyBudget = amount),
      ),
      OnboardingStep.firstExpense => FirstExpenseStep(
        categories: model.expenseCategories,
        accounts: model.draft.accounts.keys.toList(),
        expense: model.draft.firstExpense,
        onChanged: (expense) => model.edit((d) => d.firstExpense = expense),
      ),
      OnboardingStep.reminder => ReminderStep(
        selected: model.draft.reminder,
        onPick: (time) => model.edit((d) => d.reminder = time),
      ),
      OnboardingStep.ready => ReadyStep(
        budget: model.draft.monthlyBudget,
        expense: model.draft.firstExpense?.amount,
        onOpen: _continue,
      ),
      _ => const SizedBox.shrink(),
    };
  }

  String get _buttonLabel => switch (model.draft.step) {
    OnboardingStep.cost => 'Show me my plan',
    OnboardingStep.plan => 'Start my plan',
    OnboardingStep.reminder => 'Remind me',
    OnboardingStep.ready => 'Open Kuber',
    _ => 'Continue',
  };

  @override
  Widget build(BuildContext context) {
    final setup = {
      OnboardingStep.accounts,
      OnboardingStep.budget,
      OnboardingStep.firstExpense,
      OnboardingStep.reminder,
      OnboardingStep.ready,
    }.contains(model.draft.step);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) model.back();
      },
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          leading:
              model.draft.step == OnboardingStep.welcome
                  ? null
                  : IconButton(
                    onPressed: model.back,
                    icon: const Icon(Icons.arrow_back),
                    tooltip: 'Back',
                  ),
          actions: [
            if (model.canSkip)
              TextButton(onPressed: model.skip, child: const Text('Skip')),
          ],
        ),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (model.draft.step != OnboardingStep.welcome)
                  JourneyProgress(
                    chapter: _chapter,
                    progress: _chapterProgress,
                  ),
                if (setup)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: HomePreviewCard(
                      remaining: model.previewRemaining,
                      spentToday: model.draft.firstExpense?.amount,
                    ),
                  ),
                Expanded(
                  child: StepTransition(
                    key: ValueKey(model.draft.step),
                    forward: model.forward,
                    child: _body(),
                  ),
                ),
                if (model.draft.step != OnboardingStep.welcome &&
                    model.draft.step != OnboardingStep.plan &&
                    model.draft.step != OnboardingStep.ready)
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: FilledButton(
                      onPressed:
                          model.canContinue
                              ? () async {
                                if (model.draft.step ==
                                    OnboardingStep.reminder) {
                                  final time =
                                      model.draft.reminder ??
                                      (hour: 19, minute: 0);
                                  await model.enableReminder.execute(time);
                                }
                                await _continue();
                              }
                              : null,
                      child: Text(_buttonLabel),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
