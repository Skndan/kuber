import 'package:flutter/material.dart';
import 'package:kuber/core/extensions/context_extension.dart';
import 'package:kuber/core/extensions/widget_extension.dart';
import 'package:kuber/product/package/animated_flipper_counter.dart';

/// Created by Balaji Malathi on 4/20/2025 at 11:30.
class CardWidget extends StatefulWidget {
  final int funds, spentToday, dailyLimit;

  const CardWidget({
    super.key,
    required this.funds,
    required this.spentToday,
    required this.dailyLimit,
  });

  @override
  State<CardWidget> createState() => _CardWidgetState();
}

class _CardWidgetState extends State<CardWidget> {
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          height: 105,
          decoration: BoxDecoration(
            color: context.colors.primaryContainer,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
          ),
          child: Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Your Mileage",
                    style: context.textTheme.titleMedium?.copyWith(
                      color: context.colors.onPrimaryContainer,
                    ),
                  ),
                  AnimatedFlipCounter(
                    prefix: "₹",
                    value: widget.funds,
                    duration: const Duration(milliseconds: 1000),
                    negativeSignDuration: const Duration(milliseconds: 1000),
                    textStyle: context.textTheme.headlineLarge?.copyWith(
                      letterSpacing: -1,
                      fontWeight: FontWeight.w700,
                      color: context.colors.onPrimaryContainer,
                    ),
                  ),
                ],
              ),
            ],
          ).phv(16, 14),
        ),
        Row(
          children: [
            Expanded(
              child: Container(
                height: 105,
                decoration: BoxDecoration(
                  color: context.colors.errorContainer,
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(16),
                  ),
                ),
                child: Row(
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "Burned Today",
                          style: context.textTheme.titleMedium?.copyWith(
                            color: context.colors.onErrorContainer,
                          ),
                        ),
                        AnimatedFlipCounter(
                          prefix: "₹",
                          value: widget.spentToday,
                          duration: const Duration(milliseconds: 1000),
                          negativeSignDuration: const Duration(
                            milliseconds: 1000,
                          ),
                          textStyle: context.textTheme.headlineLarge?.copyWith(
                            letterSpacing: -1,
                            fontWeight: FontWeight.w700,
                            color: context.colors.onErrorContainer,
                          ),
                        ),
                      ],
                    ),
                  ],
                ).phv(16, 14),
              ),
            ),
            Expanded(
              child: Container(
                height: 105,
                decoration: BoxDecoration(
                  color: context.colors.tertiaryContainer,
                  borderRadius: const BorderRadius.only(
                    bottomRight: Radius.circular(16),
                  ),
                ),
                child: Row(
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "Daily Fuel",
                          style: context.textTheme.titleMedium?.copyWith(
                            color: context.colors.onTertiaryContainer,
                          ),
                        ),
                        AnimatedFlipCounter(
                          prefix: "₹",
                          value: widget.dailyLimit,
                          duration: const Duration(milliseconds: 1000),
                          negativeSignDuration: const Duration(
                            milliseconds: 1000,
                          ),
                          textStyle: context.textTheme.headlineLarge?.copyWith(
                            letterSpacing: -1,
                            fontWeight: FontWeight.w700,
                            color: context.colors.onTertiaryContainer,
                          ),
                        ),
                      ],
                    ),
                  ],
                ).phv(16, 14),
              ),
            ),
          ],
        ),
      ],
    ).phv(16, 16);
  }
}

class BudgetWidget extends StatefulWidget {
  final int funds, spentToday, dailyLimit;

  const BudgetWidget({
    super.key,
    required this.funds,
    required this.spentToday,
    required this.dailyLimit,
  });

  @override
  State<BudgetWidget> createState() => _BudgetWidgetState();
}

class _BudgetWidgetState extends State<BudgetWidget> {
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          height: 105,
          decoration: BoxDecoration(
            color: context.colors.primaryContainer,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
          ),
          child: Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Your Budget",
                    style: context.textTheme.titleMedium?.copyWith(
                      color: context.colors.onPrimaryContainer,
                    ),
                  ),
                  AnimatedFlipCounter(
                    prefix: widget.funds < 0 ? "-₹" : '₹',
                    value: widget.funds.round(),
                    duration: const Duration(milliseconds: 1000),
                    negativeSignDuration: const Duration(milliseconds: 1000),
                    textStyle: context.textTheme.headlineLarge?.copyWith(
                      letterSpacing: -1,
                      fontWeight: FontWeight.w700,
                      color: context.colors.onPrimaryContainer,
                    ),
                  ),
                ],
              ),
            ],
          ).phv(16, 14),
        ),
        Row(
          children: [
            Expanded(
              child: Container(
                height: 105,
                decoration: BoxDecoration(
                  color: context.colors.errorContainer,
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(16),
                  ),
                ),
                child: Row(
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "Monthly Spend",
                          style: context.textTheme.titleMedium?.copyWith(
                            color: context.colors.onErrorContainer,
                          ),
                        ),
                        AnimatedFlipCounter(
                          prefix: widget.spentToday < 0 ? "-₹" : '₹',
                          value: widget.spentToday.abs(),
                          duration: const Duration(milliseconds: 1000),
                          negativeSignDuration: const Duration(
                            milliseconds: 1000,
                          ),
                          textStyle: context.textTheme.headlineLarge?.copyWith(
                            letterSpacing: -1,
                            fontWeight: FontWeight.w700,
                            color: context.colors.onErrorContainer,
                          ),
                        ),
                      ],
                    ),
                  ],
                ).phv(16, 14),
              ),
            ),
            Expanded(
              child: Container(
                height: 105,
                decoration: BoxDecoration(
                  color: context.colors.tertiaryContainer,
                  borderRadius: const BorderRadius.only(
                    bottomRight: Radius.circular(16),
                  ),
                ),
                child: Row(
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "Remaining",
                          style: context.textTheme.titleMedium?.copyWith(
                            color: context.colors.onTertiaryContainer,
                          ),
                        ),
                        AnimatedFlipCounter(
                          prefix: widget.dailyLimit < 0 ? "-₹" : '₹',
                          value: widget.dailyLimit.abs(),
                          duration: const Duration(milliseconds: 1000),
                          negativeSignDuration: const Duration(
                            milliseconds: 1000,
                          ),
                          textStyle: context.textTheme.headlineLarge?.copyWith(
                            letterSpacing: -1,
                            fontWeight: FontWeight.w700,
                            color: context.colors.onTertiaryContainer,
                          ),
                        ),
                      ],
                    ),
                  ],
                ).phv(16, 14),
              ),
            ),
          ],
        ),
      ],
    ).phv(16, 16);
  }
}
