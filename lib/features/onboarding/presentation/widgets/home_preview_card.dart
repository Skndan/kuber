import 'package:flutter/material.dart';
import 'package:kuber/core/extensions/context_extension.dart';
import 'package:kuber/core/money/money.dart';
import 'package:kuber/product/package/animated_flipper_counter.dart';

class HomePreviewCard extends StatelessWidget {
  const HomePreviewCard({super.key, this.remaining, this.spentToday});

  final Money? remaining;
  final Money? spentToday;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.colors.primaryContainer,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("What's left"),
          if (remaining == null)
            Container(
              height: 28,
              width: 120,
              decoration: BoxDecoration(
                border: Border.all(color: context.colors.outlineVariant),
                borderRadius: BorderRadius.circular(8),
              ),
            )
          else
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: AnimatedFlipCounter(
                value: remaining!.rupees,
                prefix: '₹',
                fractionDigits: 0,
              ),
            ),
          const SizedBox(height: 8),
          Text(
            spentToday == null
                ? 'Spent today'
                : 'Spent today ₹${spentToday!.toInput}',
          ),
        ],
      ),
    );
  }
}
