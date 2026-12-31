import 'package:flutter/material.dart';
import 'package:kuber/core/extensions/string_extension.dart';
import 'package:kuber/core/money/money.dart';
import 'package:kuber/features/onboarding/domain/money_plan.dart';
import 'package:kuber/features/onboarding/domain/quiz_answers.dart';

class PlanCard extends StatelessWidget {
  const PlanCard({super.key, required this.plan, required this.loggedOnFocus});

  final MoneyPlan plan;
  final Money loggedOnFocus;

  String get _goal {
    final amount = plan.savingTarget?.toWholeAmount ?? 'money';
    final toward = switch (plan.savingFor) {
      SavingFor.trip => 'your trip',
      SavingFor.emergency => 'your emergency fund',
      SavingFor.debt => 'clearing a debt',
      SavingFor.purchase => 'something you want',
      SavingFor.family => 'your family',
      null => 'your goal',
    };
    return 'Keep $amount a month for $toward';
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Your plan', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(_goal),
            if (plan.focusArea != null)
              Text(
                'Watch ${plan.focusArea}: ${loggedOnFocus.toWholeAmount} this month',
              ),
            if (plan.smallPerDayLimit != null)
              Text(
                'Small payments target: stay under ${plan.smallPerDayLimit!.toWholeAmount} a day',
              ),
          ],
        ),
      ),
    );
  }
}
