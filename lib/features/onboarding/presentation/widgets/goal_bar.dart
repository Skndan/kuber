import 'dart:math';

import 'package:flutter/material.dart';
import 'package:kuber/core/extensions/context_extension.dart';
import 'package:kuber/core/extensions/string_extension.dart';
import 'package:kuber/core/money/money.dart';
import 'package:kuber/features/onboarding/presentation/widgets/poster.dart';

/// How much of the monthly saving target [freed] would cover.
class GoalBar extends StatelessWidget {
  const GoalBar({
    super.key,
    required this.goal,
    required this.emoji,
    required this.freed,
    required this.target,
  });

  final String goal;
  final String emoji;
  final Money freed;
  final Money target;

  @override
  Widget build(BuildContext context) {
    final color = context.saffron.foreground;
    final share = min(1.0, freed.ratioOf(target));

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: context.saffron.background,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            '$emoji Toward $goal',
            style: context.textTheme.titleMedium?.copyWith(color: color),
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: Container(
              height: 28,
              color: color.withValues(alpha: 0.16),
              child: FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: share,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            share == 1
                ? 'All ${target.toWholeAmount} a month covered'
                : '${freed.toWholeAmount} of ${target.toWholeAmount} a month',
            style: context.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w700,
              letterSpacing: -0.5,
              height: 1.15,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
