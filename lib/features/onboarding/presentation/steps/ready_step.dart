import 'package:flutter/material.dart';
import 'package:kuber/core/extensions/context_extension.dart';
import 'package:kuber/core/extensions/string_extension.dart';
import 'package:kuber/core/money/money.dart';
import 'package:kuber/features/onboarding/domain/onboarding_draft.dart';
import 'package:kuber/features/onboarding/presentation/widgets/home_block.dart';
import 'package:kuber/product/components/motion/coin_burst.dart';
import 'package:kuber/product/db/schema/category.schema.dart';

class ReadyStep extends StatelessWidget {
  const ReadyStep({
    super.key,
    required this.budget,
    required this.expense,
    required this.accountName,
    required this.reminder,
    required this.categories,
    required this.onOpen,
  });

  final Money? budget;
  final FirstExpense? expense;

  /// Where [expense] was paid from.
  final String? accountName;
  final ({int hour, int minute})? reminder;
  final List<Category> categories;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final category =
        categories.where((c) => c.name == expense?.category).firstOrNull;
    final remaining =
        budget == null ? null : budget! - (expense?.amount ?? Money.zero);
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: IntrinsicHeight(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 16),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
                    decoration: BoxDecoration(
                      color: context.colors.primaryContainer,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Day 1 of your plan is done',
                          style: context.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.6,
                            color: context.colors.onPrimaryContainer,
                          ),
                        ),
                        const SizedBox(height: 48, child: CoinBurst()),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  HomeBlock(remaining: remaining, spentToday: expense?.amount),
                  const SizedBox(height: 8),
                  if (budget case final budget?)
                    _RecapRow(
                      emoji: '🎯',
                      title: 'Monthly budget',
                      value: budget.toWholeAmount,
                    ),
                  if (expense case final expense?)
                    _RecapRow(
                      emoji: category?.icon ?? '•',
                      title: expense.category,
                      subtitle: accountName,
                      value: expense.amount.toWholeAmount,
                    ),
                  if (reminder case final time?)
                    _RecapRow(
                      emoji: '🔔',
                      title: 'Daily reminder',
                      value: TimeOfDay(
                        hour: time.hour,
                        minute: time.minute,
                      ).format(context),
                    ),
                  const SizedBox(height: 16),
                  const Spacer(),
                  FilledButton(
                    onPressed: onOpen,
                    child: const Text('Open Kuber'),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// One thing the user set up.
class _RecapRow extends StatelessWidget {
  const _RecapRow({
    required this.emoji,
    required this.title,
    required this.value,
    this.subtitle,
  });

  final String emoji;
  final String title;
  final String? subtitle;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 8),
    child: Row(
      children: [
        Container(
          width: 44,
          height: 44,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: context.colors.surfaceContainerLow,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            emoji,
            style: const TextStyle(fontSize: 20),
            textScaler: TextScaler.noScaling,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: context.textTheme.bodyLarge),
              if (subtitle case final subtitle?)
                Text(
                  subtitle,
                  style: context.textTheme.bodyMedium?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Text(
          value,
          style: context.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    ),
  );
}
