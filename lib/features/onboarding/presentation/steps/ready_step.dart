import 'package:flutter/material.dart';
import 'package:kuber/core/extensions/context_extension.dart';
import 'package:kuber/core/extensions/string_extension.dart';
import 'package:kuber/core/money/money.dart';
import 'package:kuber/features/onboarding/domain/onboarding_draft.dart';
import 'package:kuber/features/onboarding/presentation/steps/accounts_step.dart';
import 'package:kuber/features/onboarding/presentation/widgets/home_block.dart';
import 'package:kuber/product/components/motion/coin_burst.dart';
import 'package:kuber/product/db/schema/category.schema.dart';

class ReadyStep extends StatelessWidget {
  const ReadyStep({
    super.key,
    required this.budget,
    required this.expense,
    required this.categories,
    required this.onOpen,
  });

  final Money? budget;
  final FirstExpense? expense;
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
        if (expense != null) ...[
          const SizedBox(height: 16),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Container(
              width: 44,
              height: 44,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: context.colors.surfaceContainerLow,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                category?.icon ?? '•',
                style: const TextStyle(fontSize: 20),
              ),
            ),
            title: Text(expense!.category),
            subtitle: Text(starterAccountLabels[expense!.account]!),
            trailing: Text(
              expense!.amount.toWholeAmount,
              style: context.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
        const Spacer(),
        FilledButton(onPressed: onOpen, child: const Text('Open Kuber')),
      ],
              ),
            ),
          ),
        );
      },
    );
  }
}
