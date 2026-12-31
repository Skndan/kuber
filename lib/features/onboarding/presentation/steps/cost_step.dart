import 'package:flutter/material.dart';
import 'package:kuber/core/extensions/context_extension.dart';
import 'package:kuber/core/extensions/string_extension.dart';
import 'package:kuber/features/onboarding/domain/cost_of_waiting.dart';
import 'package:kuber/features/onboarding/domain/money_plan.dart';
import 'package:kuber/features/onboarding/domain/quiz_answers.dart';
import 'package:kuber/product/components/motion/count_up_amount.dart';

class CostStep extends StatelessWidget {
  const CostStep({
    super.key,
    required this.cards,
    required this.positive,
    required this.plan,
    required this.savingFor,
  });

  final List<CostCard> cards;
  final bool positive;
  final MoneyPlan plan;
  final SavingFor? savingFor;

  String _goal() => switch (savingFor) {
    SavingFor.emergency => 'your emergency fund',
    SavingFor.trip => 'your trip',
    SavingFor.debt => 'clearing a debt',
    SavingFor.purchase => 'something you want',
    SavingFor.family => 'your family',
    null => 'what you are saving for',
  };

  String _tight(CostCard card) => switch (card.tightTime) {
    TightTime.lastWeek => 'last week',
    TightTime.midMonth => 'mid-month',
    TightTime.early => 'soon after payday',
    _ => 'sometimes',
  };

  @override
  Widget build(BuildContext context) {
    if (positive || cards.isEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
            decoration: BoxDecoration(
              color: context.colors.secondaryContainer,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'If nothing changes',
                  style: context.textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.6,
                    color: context.colors.onSecondaryContainer,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'You already know your numbers. Kuber keeps them in one place.',
                  style: context.textTheme.bodyLarge?.copyWith(
                    color: context.colors.onSecondaryContainer,
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    }

    final small = cards.where((c) => c.kind == CostKind.smallPayments).firstOrNull;

    return ListView(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
          decoration: BoxDecoration(
            color: context.colors.secondaryContainer,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'If nothing changes',
                style: context.textTheme.titleMedium?.copyWith(
                  color: context.colors.onSecondaryContainer,
                ),
              ),
              const SizedBox(height: 8),
              if (small != null) ...[
                Text(
                  small.yearly!.toWholeAmount,
                  style: context.textTheme.displaySmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    letterSpacing: -1.2,
                    color: context.colors.onSecondaryContainer,
                  ),
                ),
                Text(
                  'a year from small payments',
                  style: context.textTheme.titleMedium?.copyWith(
                    color: context.colors.onSecondaryContainer,
                  ),
                ),
                const SizedBox(height: 8),
                CountUpAmount(monthly: small.monthly!, yearly: small.yearly!),
                const SizedBox(height: 8),
                Text(
                  '${small.monthly!.toWholeAmount} a month. That is your own estimate of small payments. Without a record, you can\'t tell which ones were worth it.',
                  style: context.textTheme.bodyLarge?.copyWith(
                    color: context.colors.onSecondaryContainer,
                  ),
                ),
              ] else
                Text(
                  'Without a running total, the same leaks keep going.',
                  style: context.textTheme.headlineSmall?.copyWith(
                    color: context.colors.onSecondaryContainer,
                  ),
                ),
            ],
          ),
        ),
        for (final card in cards)
          if (card.kind != CostKind.smallPayments) ...[
            const SizedBox(height: 12),
            Text(switch (card.kind) {
              CostKind.unknownLastMonth =>
                "You couldn't say what last month cost. Without a record, next month is likely to end the same way.",
              CostKind.tight =>
                'It gets tight ${_tight(card)}. Without a running total, you find out when it\'s already late.',
              CostKind.sms =>
                'From January 2027, several banks stop SMS alerts for payments of ₹500 or less. Email alerts continue, but small payments are easier to miss.',
              CostKind.smallPayments => '',
            }, style: context.textTheme.bodyLarge),
          ],
        if (plan.freedPerMonth != null) ...[
          const SizedBox(height: 16),
          Text(
            'Cutting one in five small payments would free about ${plan.freedPerMonth!.toWholeAmount} a month for ${_goal()}.',
            style: context.textTheme.bodyLarge,
          ),
        ],
      ],
    );
  }
}
