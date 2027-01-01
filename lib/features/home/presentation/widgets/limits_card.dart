import 'dart:math';

import 'package:flutter/material.dart';
import 'package:kuber/core/extensions/context_extension.dart';
import 'package:kuber/core/extensions/string_extension.dart';
import 'package:kuber/core/money/money.dart';
import 'package:kuber/features/budget/presentation/budget_progress_color.dart';
import 'package:kuber/features/home/domain/home_insights.dart';
import 'package:kuber/features/home/presentation/widgets/home_card.dart';

/// The category limits closest to running out.
class LimitsCard extends StatelessWidget {
  const LimitsCard({super.key, required this.limits, required this.onTap});

  static const _shown = 3;

  final List<LimitStatus> limits;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => HomeCard(
    title: 'Limits to watch',
    onTap: onTap,
    children: [
      for (final limit in limits.take(_shown)) ...[
        const SizedBox(height: 16),
        _row(context, limit),
      ],
      if (limits.length > _shown) ...[
        const SizedBox(height: 12),
        Text(
          '${limits.length - _shown} more in Budget',
          style: context.textTheme.bodyMedium,
        ),
      ],
    ],
  );

  Widget _row(BuildContext context, LimitStatus limit) {
    final ratio = limit.spent.ratioOf(limit.planned);
    final left = limit.planned - limit.spent;
    final color = budgetProgressColor(context, ratio);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                '${limit.category.icon} ${limit.category.name}'.trim(),
                style: context.textTheme.titleMedium,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              left < Money.zero
                  ? '${(-left).toWholeAmount} over'
                  : '${left.toWholeAmount} left',
              style: context.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Container(
            height: 16,
            color: color.withValues(alpha: 0.2),
            alignment: Alignment.centerLeft,
            child: FractionallySizedBox(
              widthFactor: min(1, ratio),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const SizedBox.expand(),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
