import 'package:flutter/material.dart';
import 'package:kuber/features/onboarding/domain/money_check.dart';
import 'package:kuber/features/onboarding/domain/quiz_answers.dart';
import 'package:kuber/product/components/motion/money_check_reveal.dart';

class MoneyCheckStep extends StatelessWidget {
  const MoneyCheckStep({
    super.key,
    required this.weak,
    required this.tracking,
  });

  final List<MoneyArea> weak;
  final TrackingHabit? tracking;

  static const _copy = {
    MoneyArea.knowing: (
      'Knowing',
      'Record each expense.',
      'A running total by category.',
    ),
    MoneyArea.planning: (
      'Planning',
      'Set one monthly number.',
      "Shows what's left after every expense.",
    ),
    MoneyArea.early: (
      'Catching it early',
      'Check before you spend.',
      "What's left is the first thing on home.",
    ),
    MoneyArea.oneView: (
      'One view',
      'Bring them together.',
      'Every account and cash in one list.',
    ),
    MoneyArea.consistency: (
      'Sticking with it',
      'A small daily habit.',
      'A daily reminder and a quick log.',
    ),
  };

  @override
  Widget build(BuildContext context) {
    final now = switch (tracking) {
      TrackingHabit.bankSms => (
        'Separate messages, no budget',
        'One total against your budget',
      ),
      TrackingHabit.notes => ('You do the adding up', 'Kuber adds it up'),
      TrackingHabit.otherApp => (
        "You've used an app. Here's what your answers say to fix next",
        weak.map((a) => _copy[a]!.$1).join(', '),
      ),
      _ => ('No total to check', 'A total after every expense'),
    };

    return ListView(
      children: [
        Text(
          "Here's where your money gets away",
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 12),
        MoneyCheckReveal(
          areas: [
            for (final area in MoneyArea.values)
              (title: _copy[area]!.$1, weak: weak.contains(area)),
          ],
        ),
        for (final area in weak) ...[
          const SizedBox(height: 8),
          Text('${_copy[area]!.$1}: ${_copy[area]!.$2}'),
          Text('Kuber: ${_copy[area]!.$3}'),
        ],
        const SizedBox(height: 16),
        Text('Now and with Kuber', style: Theme.of(context).textTheme.titleMedium),
        Text('${now.$1} becomes ${now.$2}'),
        const SizedBox(height: 16),
        Text(
          weak.isEmpty
              ? "You're already on top of it. Kuber keeps it all in one place."
              : "You need one place that does all of this. That's Kuber.",
        ),
      ],
    );
  }
}
