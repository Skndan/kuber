import 'package:flutter/material.dart';
import 'package:kuber/core/extensions/context_extension.dart';
import 'package:kuber/core/money/money.dart';
import 'package:kuber/product/package/animated_flipper_counter.dart';

/// Compact version of the home budget block, used while onboarding fills it in.
class HomeBlock extends StatelessWidget {
  const HomeBlock({
    super.key,
    this.remaining,
    this.spentToday,
    this.compact = false,
  });

  final Money? remaining;
  final Money? spentToday;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    // Grows with large text, so the label and amount always fit.
    final extra = 56 * (MediaQuery.textScalerOf(context).scale(1) - 1);
    final height = (compact ? 88.0 : 104.0) + (extra > 0 ? extra : 0);
    return Column(
      children: [
        _panel(
          context,
          color: context.colors.primaryContainer,
          onColor: context.colors.onPrimaryContainer,
          label: "What's left",
          amount: remaining,
          height: height,
          radius: const BorderRadius.vertical(top: Radius.circular(16)),
        ),
        Row(
          children: [
            Expanded(
              child: _panel(
                context,
                color: context.colors.errorContainer,
                onColor: context.colors.onErrorContainer,
                label: 'Spent today',
                amount: spentToday,
                height: height,
                radius: const BorderRadius.only(
                  bottomLeft: Radius.circular(16),
                ),
              ),
            ),
            Expanded(
              child: _panel(
                context,
                color: context.colors.tertiaryContainer,
                onColor: context.colors.onTertiaryContainer,
                label: 'Daily average',
                amount: remaining,
                height: height,
                radius: const BorderRadius.only(
                  bottomRight: Radius.circular(16),
                ),
                hideAmount: true,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _panel(
    BuildContext context, {
    required Color color,
    required Color onColor,
    required String label,
    required Money? amount,
    required double height,
    required BorderRadius radius,
    bool hideAmount = false,
  }) {
    return Container(
      height: height,
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(16, compact ? 8 : 12, 16, compact ? 8 : 12),
      decoration: BoxDecoration(color: color, borderRadius: radius),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: (compact
                    ? context.textTheme.titleSmall
                    : context.textTheme.titleMedium)
                ?.copyWith(color: onColor),
          ),
          if (hideAmount)
            Text(
              remaining == null ? 'After a budget' : 'This month',
              style: context.textTheme.titleSmall?.copyWith(color: onColor),
            )
          else if (amount == null)
            Text(
              '--',
              style: (compact
                      ? context.textTheme.headlineSmall
                      : context.textTheme.headlineLarge)
                  ?.copyWith(
                    letterSpacing: -1,
                    fontWeight: FontWeight.w700,
                    color: onColor,
                  ),
            )
          else
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: AnimatedFlipCounter(
                prefix: '₹',
                value: amount.rupees,
                fractionDigits: 0,
                textStyle: (compact
                        ? context.textTheme.headlineSmall
                        : context.textTheme.headlineLarge)
                    ?.copyWith(
                      letterSpacing: -1,
                      fontWeight: FontWeight.w700,
                      color: onColor,
                    ),
              ),
            ),
        ],
      ),
    );
  }
}
