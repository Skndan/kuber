import 'package:flutter/material.dart';
import 'package:kuber/core/extensions/context_extension.dart';
import 'package:kuber/core/extensions/string_extension.dart';
import 'package:kuber/features/home/domain/home_insights.dart';
import 'package:kuber/features/home/presentation/widgets/home_card.dart';

/// This month's top merchants and the ways the user paid.
class PaidCard extends StatelessWidget {
  const PaidCard({super.key, required this.merchants, required this.modes});

  final List<PaidTotal> merchants;
  final List<PaidTotal> modes;

  static String _modeEmoji(String mode) => switch (mode) {
    'Cash' => '💰',
    'UPI' => '📱',
    'Card' => '💳',
    'Bank Transfer' => '🏦',
    _ => '🪙',
  };

  @override
  Widget build(BuildContext context) => HomeCard(
    title: 'Where you paid',
    children: [
      for (final (i, merchant) in merchants.take(3).indexed)
        Padding(
          padding: const EdgeInsets.only(top: 12),
          child: Row(
            children: [
              ExcludeSemantics(
                child: Text(
                  const ['🥇', '🥈', '🥉'][i],
                  style: const TextStyle(fontSize: 20),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  merchant.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.textTheme.titleMedium,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                merchant.amount.toWholeAmount,
                style: context.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      if (modes.isNotEmpty) ...[
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final mode in modes)
              HomeChip(
                emoji: _modeEmoji(mode.name),
                label: '${mode.name} ${mode.amount.toWholeAmount}',
              ),
          ],
        ),
      ],
    ],
  );
}
