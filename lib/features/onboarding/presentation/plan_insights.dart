import 'package:kuber/core/extensions/string_extension.dart';
import 'package:kuber/features/onboarding/domain/money_check.dart';
import 'package:kuber/features/onboarding/domain/money_plan.dart';
import 'package:kuber/features/onboarding/domain/onboarding_draft.dart';
import 'package:kuber/features/onboarding/domain/quiz_answers.dart';
import 'package:kuber/features/onboarding/domain/quiz_questions.dart';
import 'package:kuber/features/onboarding/presentation/money_area_copy.dart';
import 'package:kuber/features/onboarding/presentation/saving_for_copy.dart';

/// One part of the plan: a short [chip], and what it means once tapped.
typedef PlanInsight =
    ({String emoji, String chip, String label, String title, String body});

List<PlanInsight> planInsights(MoneyPlan plan) => [
  _goal(plan),
  if (plan.smallPerDayLimit != null) _limit(plan),
  if (plan.focusArea case final area?) _focus(area),
  _fixFirst(plan.fixFirst),
  _habit(plan.obstacle),
];

PlanInsight _goal(MoneyPlan plan) {
  final target = plan.savingTarget;
  final goal = savingForLabel(plan.savingFor);
  return (
    emoji: savingForEmoji(plan.savingFor),
    chip: '${target?.toWholeAmount ?? 'Save'} for $goal',
    label: 'Your goal',
    title:
        target == null
            ? 'Keep a little each month'
            : 'Keep ${target.toWholeAmount} a month',
    body:
        target == null
            ? 'Any amount gets you closer.'
            : "That's ${(target * 12).toWholeAmount} in a year.",
  );
}

PlanInsight _limit(MoneyPlan plan) {
  final limit = plan.smallPerDayLimit!.toWholeAmount;
  final freed = plan.freedPerMonth;
  final target = plan.savingTarget;
  return (
    emoji: '🪙',
    chip: '$limit a day',
    label: 'Small payments',
    title: 'Stay under $limit a day',
    body: switch ((freed, target)) {
      (null, _) => "That's about what you spend now.",
      (final freed?, null) => 'That frees ${freed.toWholeAmount} a month.',
      (final freed?, final target?) when freed.paise >= target.paise =>
        'That frees ${freed.toWholeAmount} a month. Your goal is covered.',
      (final freed?, final target?) =>
        'That frees ${freed.toWholeAmount} of your ${target.toWholeAmount} a month.',
    },
  );
}

/// Uses the emoji from the quiz option, so the answer is easy to recognise.
PlanInsight _focus(String area) => (
  emoji:
      questionFor(
        OnboardingStep.categories,
      )?.options.where((option) => option.$1 == area).firstOrNull?.$2 ??
      '🎯',
  chip: area,
  label: 'Watch',
  title: 'Spend less on $area',
  body: 'You picked this one to cut down.',
);

PlanInsight _fixFirst(MoneyArea? area) {
  if (area == null) {
    return (
      emoji: '💪',
      chip: 'Good habits',
      label: 'Keep going',
      title: 'Your habits already work',
      body: 'Kuber keeps it all in one place.',
    );
  }
  final (emoji, chip) = switch (area) {
    MoneyArea.knowing => ('🔍', 'Where it went'),
    MoneyArea.planning => ('📝', 'Plan the month'),
    MoneyArea.early => ('⚡', 'Overspending'),
    MoneyArea.oneView => ('👛', 'One view'),
    MoneyArea.consistency => ('🔁', 'Stick with it'),
  };
  return (
    emoji: emoji,
    chip: chip,
    label: 'Fix first',
    title: moneyAreaLabel(area),
    body: moneyAreaAction(area),
  );
}

PlanInsight _habit(Obstacle? obstacle) {
  final (emoji, chip, title, body) = switch (obstacle) {
    Obstacle.forget => (
      '🔔',
      'Reminder',
      'A reminder at a time you pick',
      'One less thing to remember.',
    ),
    Obstacle.typing => (
      '⌨️',
      'Less typing',
      'Amount and category only',
      "That's all you fill in.",
    ),
    Obstacle.interest => (
      '☝️',
      'One log a day',
      'One small log a day',
      'Small enough to keep doing.',
    ),
    Obstacle.avoidance => (
      '👀',
      'One number',
      'Look at one number',
      "Just what's left this month.",
    ),
    null => (
      '✍️',
      'Log as you go',
      'Log expenses as they happen',
      'Easier than remembering later.',
    ),
  };
  return (
    emoji: emoji,
    chip: chip,
    label: 'Your habit',
    title: title,
    body: body,
  );
}
