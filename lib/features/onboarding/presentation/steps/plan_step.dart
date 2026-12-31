import 'package:flutter/material.dart';
import 'package:kuber/core/extensions/string_extension.dart';
import 'package:kuber/features/onboarding/domain/money_check.dart';
import 'package:kuber/features/onboarding/domain/money_plan.dart';
import 'package:kuber/features/onboarding/domain/quiz_answers.dart';
import 'package:kuber/product/components/motion/plan_assembly.dart';

class PlanStep extends StatelessWidget {
  const PlanStep({super.key, required this.plan, required this.onStart});

  final MoneyPlan plan;
  final VoidCallback onStart;

  String _goal() {
    final amount = plan.savingTarget?.toWholeAmount ?? 'money';
    final toward = switch (plan.savingFor) {
      SavingFor.emergency => 'your emergency fund',
      SavingFor.trip => 'your trip',
      SavingFor.debt => 'clearing a debt',
      SavingFor.purchase => 'something you want',
      SavingFor.family => 'your family',
      null => 'your goal',
    };
    return 'Keep $amount a month for $toward';
  }

  String _habit() => switch (plan.obstacle) {
    Obstacle.forget => 'A reminder at a time you pick.',
    Obstacle.typing => 'Amount and category only.',
    Obstacle.interest => 'One small log a day.',
    Obstacle.avoidance => "Look at one number: what's left this month.",
    null => 'Log expenses as they happen.',
  };

  String _fix(MoneyArea? area) => switch (area) {
    MoneyArea.knowing => 'Knowing where it went',
    MoneyArea.planning => 'Planning the month',
    MoneyArea.early => 'Catching overspend early',
    MoneyArea.oneView => 'One view of every account',
    MoneyArea.consistency => 'Sticking with it',
    null => 'Keep the habits that already work',
  };

  @override
  Widget build(BuildContext context) {
    final lines = [
      _goal(),
      if (plan.freedPerMonth != null)
        'Cutting one in five small payments covers about ${plan.freedPerMonth!.toWholeAmount} of it',
      'Fix first: ${_fix(plan.fixFirst)}',
      'Monthly budget: ${plan.monthlyBudget.toWholeAmount}',
      if (plan.smallPerDayLimit != null)
        'Stay under ${plan.smallPerDayLimit!.toWholeAmount} a day',
      if (plan.focusArea != null) 'Watch: ${plan.focusArea}',
      _habit(),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Your personal plan',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 12),
        Expanded(
          child: PlanAssembly(
            lines: lines,
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final line in lines)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Text(line),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
        FilledButton(onPressed: onStart, child: const Text('Start my plan')),
      ],
    );
  }
}
