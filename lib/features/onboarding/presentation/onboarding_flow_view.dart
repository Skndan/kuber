import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:kuber/app/router/routes.dart';
import 'package:kuber/core/base/base_state.dart';
import 'package:kuber/features/onboarding/domain/onboarding_draft.dart';
import 'package:kuber/features/onboarding/domain/quiz_questions.dart';
import 'package:kuber/features/onboarding/presentation/onboarding_flow_viewmodel.dart';
import 'package:kuber/features/onboarding/presentation/steps/accounts_step.dart';
import 'package:kuber/features/onboarding/presentation/steps/budget_step.dart';
import 'package:kuber/features/onboarding/presentation/steps/cost_step.dart';
import 'package:kuber/features/onboarding/presentation/steps/first_expense_step.dart';
import 'package:kuber/features/onboarding/presentation/steps/money_check_step.dart';
import 'package:kuber/features/onboarding/presentation/steps/name_step.dart';
import 'package:kuber/features/onboarding/presentation/steps/plan_step.dart';
import 'package:kuber/features/onboarding/presentation/steps/question_step.dart';
import 'package:kuber/features/onboarding/presentation/steps/ready_step.dart';
import 'package:kuber/features/onboarding/presentation/steps/reminder_step.dart';
import 'package:kuber/features/onboarding/presentation/steps/welcome_step.dart';
import 'package:kuber/features/onboarding/presentation/widgets/home_block.dart';
import 'package:kuber/product/components/motion/journey_progress.dart';
import 'package:kuber/product/components/motion/reduce_motion.dart';
import 'package:kuber/product/components/motion/step_transition.dart';
import 'package:kuber/product/components/ui/keypad.dart';

class OnboardingFlowView extends StatefulWidget {
  const OnboardingFlowView({super.key});

  @override
  State<OnboardingFlowView> createState() => _OnboardingFlowViewState();
}

class _OnboardingFlowViewState
    extends BaseState<OnboardingFlowView, OnboardingFlowViewModel> {
  var _keypadOpen = false;
  var _advancing = false;

  double get _chapterProgress {
    const chapters = <List<OnboardingStep>>[
      [
        OnboardingStep.name,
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
    OnboardingStep.name ||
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

  Future<void> _select(String label) async {
    await model.answer(label);
    final question = questionFor(model.draft.step);
    if (question == null || question.multi || !model.canContinue) return;
    if (_advancing) return;
    _advancing = true;
    final pause = mounted && !reduceMotion(context);
    if (pause) {
      await Future<void>.delayed(const Duration(milliseconds: 180));
    }
    if (mounted) await model.next();
    _advancing = false;
  }

  Widget _body() {
    final step = model.draft.step;
    final question = questionFor(step);
    if (step == OnboardingStep.welcome) {
      return WelcomeStep(onStart: model.next);
    }
    if (step == OnboardingStep.name) {
      return NameStep(
        name: model.draft.name,
        onChanged: (name) => model.edit((d) => d.name = name),
      );
    }
    if (question != null) {
      var options = question.options;
      if (step == OnboardingStep.focus) {
        final categoryOptions =
            questionFor(OnboardingStep.categories)?.options ?? const [];
        options = [
          for (final area in model.draft.areas)
            (
              area,
              categoryOptions
                      .where((option) => option.$1 == area)
                      .firstOrNull
                      ?.$2 ??
                  '🎯',
            ),
        ];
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
        selected: model.selectedLabels,
        multi: question.multi,
        layout: layoutFor(step),
        chapterMessage: model.chapterMessage,
        onSelect: _select,
      );
    }
    return switch (step) {
      OnboardingStep.moneyCheck => MoneyCheckStep(story: model.monthStory),
      OnboardingStep.cost => CostStep(
        quiz: model.draft.quiz,
        plan: model.plan,
        onCut: model.chooseCut,
        onKeep: model.chooseKeep,
        onChangeEnd: model.persist,
      ),
      OnboardingStep.plan => PlanStep(plan: model.plan, onStart: _continue),
      OnboardingStep.accounts => AccountsStep(
        accounts: model.draft.accounts,
        onAdd: model.addAccount,
        onRemove:
            (id) => model.edit(
              (d) => d.accounts.removeWhere((account) => account.id == id),
            ),
        onAmount:
            (id, amount) => model.editAccount(id, (a) => a.amount = amount),
        onName: (id, name) => model.editAccount(id, (a) => a.name = name),
      ),
      OnboardingStep.budget => BudgetStep(
        amount: model.draft.budget ?? model.suggestedBudget,
        suggested: model.suggestedBudget,
        period: model.draft.budgetPeriod,
        onPeriod: model.chooseBudgetPeriod,
        // Money in hand says little about a day's or a year's budget.
        available:
            model.draft.budgetPeriod == 'monthly'
                ? availableMoney(model.draft.accounts)
                : null,
        onChanged: (amount) => model.edit((d) => d.budget = amount),
      ),
      OnboardingStep.firstExpense => FirstExpenseStep(
        categories: model.expenseCategories,
        accounts: model.draft.accounts,
        expense: model.draft.firstExpense,
        onChanged: (expense) => model.edit((d) => d.firstExpense = expense),
      ),
      OnboardingStep.reminder => ReminderStep(
        selected: model.draft.reminder,
        example: model.reminderExample,
        onPick: (time) => model.edit((d) => d.reminder = time),
      ),
      OnboardingStep.ready => ReadyStep(
        budget: model.draft.budget,
        budgetTitle: model.draft.budgetTitle,
        expense: model.draft.firstExpense,
        dailyAverage: model.previewDailyAverage(),
        accountName: switch (model.draft.expenseAccount) {
          final account? => accountLabel(account, model.draft.accounts),
          null => null,
        },
        reminder: model.draft.reminder,
        categories: model.expenseCategories,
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
    // Stays in view so the user sees the expense come off the budget.
    final pinnedBlock = model.draft.step == OnboardingStep.firstExpense;

    // Done on the keypad brings Continue back.
    final typingAmount =
        _keypadOpen && model.draft.step == OnboardingStep.accounts;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) model.back();
      },
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          elevation: 0,
          scrolledUnderElevation: 0,
          backgroundColor: Theme.of(context).colorScheme.surface,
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
        body: KeypadHost(
          onOpenChanged: (open) => setState(() => _keypadOpen = open),
          child: SafeArea(
            child: Padding(
              padding: EdgeInsets.only(
                top: 16,
                bottom:
                    typingAmount
                        ? 0
                        : _keypadOpen
                        ? 8
                        : 16,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (model.draft.step != OnboardingStep.welcome)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: JourneyProgress(
                        chapter: _chapter,
                        progress: _chapterProgress,
                      ),
                    ),
                  // if (pinnedBlock)
                  //   Padding(
                  //     padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                  //     child: HomeBlock(
                  //       remaining: model.previewRemaining,
                  //       spentToday: model.draft.firstExpense?.amount,
                  //       compact: true,
                  //     ),
                  //   ),
                  Expanded(
                    child: StepTransition(
                      key: ValueKey(model.draft.step),
                      forward: model.forward,
                      child: Padding(
                        // The accounts step pads itself, so its name strip can
                        // run edge to edge with the keypad.
                        padding: EdgeInsets.symmetric(
                          horizontal:
                              model.draft.step == OnboardingStep.accounts
                                  ? 0
                                  : 16,
                        ),
                        child: _body(),
                      ),
                    ),
                  ),
                  if (model.showContinue && !typingAmount)
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                        child: FilledButton(
                          onPressed:
                              model.canContinue && !model.enableReminder.running
                                  ? () async {
                                    if (model.draft.step ==
                                        OnboardingStep.reminder) {
                                      final time = model.draft.reminder;
                                      if (time == null) return;
                                      await model.enableReminder.execute(time);
                                      return;
                                    }
                                    await _continue();
                                  }
                                  : null,
                          child: Text(_buttonLabel),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
