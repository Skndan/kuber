import 'package:flutter/material.dart';
import 'package:kuber/core/extensions/context_extension.dart';
import 'package:kuber/core/extensions/string_extension.dart';
import 'package:kuber/core/money/money.dart';
import 'package:kuber/features/home/domain/home_insights.dart';
import 'package:kuber/features/home/presentation/widgets/home_card.dart';
import 'package:kuber/product/db/schema/account.schema.dart';

/// What is left after spending, including spending on cards. Loans are shown
/// apart, as they can be far larger than the money in hand.
class MoneyCard extends StatelessWidget {
  const MoneyCard({
    super.key,
    required this.accounts,
    required this.spent,
    required this.onTap,
  });

  static const _shown = 4;

  final List<Account> accounts;

  /// Spending in the current month cycle. Balances already include it.
  final Money spent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final held = moneyHeld(accounts);
    return HomeCard(
      title: 'Money you have',
      onTap: onTap,
      children: [
        HomeAmount((held.have - held.cards).toWholeAmount),
        if (spent > Money.zero)
          Text(
            'left after ${spent.toWholeAmount} spent this month',
            style: context.textTheme.titleMedium,
          ),
        if (held.cards > Money.zero)
          Text(
            '💳 ${held.cards.toWholeAmount} owed on cards, already taken off',
            style: context.textTheme.titleSmall,
          ),
        if (held.loans > Money.zero)
          Text(
            '🏠 You owe ${held.loans.toWholeAmount} on loans',
            style: context.textTheme.titleMedium?.copyWith(
              color: context.colors.error,
            ),
          ),
        if (accounts.length > 1) ...[
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final account in accounts.take(_shown))
                HomeChip(
                  emoji: account.accountType?.icon ?? '📁',
                  label:
                      '${account.name ?? 'Account'} ${account.balance.toWholeAmount}',
                ),
              if (accounts.length > _shown)
                HomeChip(emoji: '➕', label: '${accounts.length - _shown} more'),
            ],
          ),
        ],
      ],
    );
  }
}
