import 'package:flutter/material.dart';
import 'package:kuber/core/extensions/string_extension.dart';
import 'package:kuber/features/onboarding/domain/cost_of_waiting.dart';
import 'package:kuber/features/onboarding/domain/money_plan.dart';
import 'package:kuber/features/onboarding/domain/quiz_answers.dart';
import 'package:kuber/product/components/motion/coin_fall.dart';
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
      return const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('If nothing changes'),
          SizedBox(height: 12),
          Text(
            'You already know your numbers. Kuber keeps them in one place.',
          ),
        ],
      );
    }

    return ListView(
      children: [
        Text(
          'If nothing changes',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 80, child: CoinFall(scene: CoinScene.drain)),
        for (final card in cards) ...[
          const SizedBox(height: 12),
          switch (card.kind) {
            CostKind.smallPayments => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CountUpAmount(monthly: card.monthly!, yearly: card.yearly!),
                Text(
                  '${card.monthly!.toWholeAmount} a month. ${card.yearly!.toWholeAmount} a year. That is your own estimate of small payments. Without a record, you can\'t tell which ones were worth it.',
                ),
              ],
            ),
            CostKind.unknownLastMonth => const Text(
              "You couldn't say what last month cost. Without a record, next month is likely to end the same way.",
            ),
            CostKind.tight => Text(
              'It gets tight ${_tight(card)}. Without a running total, you find out when it\'s already late.',
            ),
            CostKind.sms => const Text(
              'From January 2027, several banks stop SMS alerts for payments of ₹500 or less. Email alerts continue, but small payments are easier to miss.',
            ),
          },
        ],
        if (plan.freedPerMonth != null) ...[
          const SizedBox(height: 16),
          Text(
            'Cutting one in five small payments would free about ${plan.freedPerMonth!.toWholeAmount} a month for ${_goal()}.',
          ),
        ],
      ],
    );
  }
}
