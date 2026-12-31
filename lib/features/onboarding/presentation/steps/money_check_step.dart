import 'package:flutter/material.dart';
import 'package:kuber/core/extensions/context_extension.dart';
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
    final strong = [
      for (final area in MoneyArea.values)
        if (!weak.contains(area)) area,
    ];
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
                "Here's where your money gets away",
                style: context.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.6,
                  height: 1.15,
                  color: context.colors.onSecondaryContainer,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                weak.isEmpty
                    ? "You're already on top of it. Kuber keeps it all in one place."
                    : "You need one place that does all of this. That's Kuber.",
                style: context.textTheme.bodyLarge?.copyWith(
                  color: context.colors.onSecondaryContainer,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        MoneyCheckReveal(
          areas: [
            for (final area in weak)
              (title: _copy[area]!.$1, weak: true),
            for (final area in strong)
              (title: _copy[area]!.$1, weak: false),
          ],
        ),
        for (final area in weak) ...[
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: context.colors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _copy[area]!.$1,
                  style: context.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(_copy[area]!.$2),
                Text(
                  'Kuber: ${_copy[area]!.$3}',
                  style: context.textTheme.bodyMedium?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
        if (strong.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text(
            'Already working',
            style: context.textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final area in strong)
                Chip(label: Text(_copy[area]!.$1)),
            ],
          ),
        ],
        const SizedBox(height: 16),
        Text('Now and with Kuber', style: context.textTheme.titleMedium),
        const SizedBox(height: 4),
        Text('${now.$1} becomes ${now.$2}'),
      ],
    );
  }
}
