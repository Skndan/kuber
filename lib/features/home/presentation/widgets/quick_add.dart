import 'package:flutter/material.dart';
import 'package:kuber/core/extensions/context_extension.dart';
import 'package:kuber/features/onboarding/presentation/widgets/poster.dart';
import 'package:kuber/product/components/motion/pressable_scale.dart';

class QuickAdd extends StatelessWidget {
  const QuickAdd({
    super.key,
    required this.onExpense,
    required this.onIncome,
    required this.onTransfer,
  });

  final VoidCallback onExpense;
  final VoidCallback onIncome;
  final VoidCallback onTransfer;

  @override
  Widget build(BuildContext context) {
    final expense = (
      background: context.colors.inverseSurface,
      foreground: context.colors.onInverseSurface,
    );
    return Row(
      children: [
        Expanded(child: _tile(context, '💸', 'Expense', expense, onExpense)),
        const SizedBox(width: 8),
        Expanded(child: _tile(context, '💰', 'Income', context.lime, onIncome)),
        const SizedBox(width: 8),
        Expanded(
          child: _tile(context, '🔁', 'Transfer', context.saffron, onTransfer),
        ),
      ],
    );
  }

  Widget _tile(
    BuildContext context,
    String emoji,
    String label,
    CardColors card,
    VoidCallback onTap,
  ) => Semantics(
    button: true,
    label: 'Add ${label.toLowerCase()}',
    excludeSemantics: true,
    onTap: onTap,
    child: PressableScale(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
        decoration: BoxDecoration(
          color: card.background,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 24)),
            const SizedBox(height: 4),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                style: context.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: card.foreground,
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
