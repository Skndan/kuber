import 'package:flutter/material.dart';
import 'package:kuber/core/extensions/context_extension.dart';
import 'package:kuber/core/extensions/widget_extension.dart';
import 'package:lottie/lottie.dart';

/// Created by Balaji Malathi on 5/8/2025 at 18:05.
class SubscriptionCta extends StatelessWidget {
  const SubscriptionCta({super.key, this.isPaid = true});

  final bool isPaid;

  @override
  Widget build(BuildContext context) {
    return isPaid
        ? const SizedBox.shrink()
        : Padding(
          padding: context.paddingHighAll,
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () {},
            child: Container(
              padding: context.paddingHighAll,
              decoration: BoxDecoration(
                color: context.colors.secondaryContainer.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Lottie.network(
                              'https://fonts.gstatic.com/s/e/notoemoji/latest/1f31f/lottie.json',
                              height: 20,
                              width: 20,
                            ).pr(8),
                            Text(
                              "Unlock Premium Features",
                              style: context.textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ).pb(8),
                        Text(
                          "Take control of your finances and start saving today!",
                          style: context.textTheme.bodySmall?.copyWith(
                            color: context.colors.onSurface.withValues(alpha: 0.5),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.chevron_right_rounded),
                ],
              ),
            ),
          ),
        );
  }
}
