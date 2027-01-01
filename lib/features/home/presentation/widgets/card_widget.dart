import 'package:go_router/go_router.dart';
import 'package:kuber/app/router/routes.dart';
import 'package:kuber/core/money/money.dart';
import 'package:kuber/features/home/presentation/home_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:kuber/core/base/base_state.dart';
import 'package:kuber/core/extensions/context_extension.dart';
import 'package:kuber/core/extensions/string_extension.dart';
import 'package:kuber/core/extensions/widget_extension.dart';
import 'package:kuber/product/package/animated_flipper_counter.dart';
import 'package:kuber/features/home/presentation/widgets/period_toggle.dart';
import 'package:shimmer/shimmer.dart';

/// Created by Balaji Malathi on 4/20/2025 at 11:30.
class CardWidget extends StatefulWidget {
  const CardWidget({super.key});

  @override
  State<CardWidget> createState() => _CardWidgetState();
}

class _CardWidgetState extends BaseState<CardWidget, HomeViewModel> {
  @override
  void initState() {
    super.initState();
    // The parent HomeView listens to the same model and is still building.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _load('monthly');
    });
  }

  Future<void> _load(String period) async {
    if (model.loadSummary.running) return;
    await model.loadSummary.execute(period);
  }

  @override
  Widget build(BuildContext context) {
    if (model.loadSummary.completed && model.summary == null) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
        child: SizedBox(
          width: double.infinity,
          height: 56,
          child: FilledButton(
            onPressed: () => context.push(Routes.budgetForm),
            child: const Text('Set a monthly budget'),
          ),
        ),
      );
    }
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
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    model.cardContent == null
                        ? textLoading(
                          width: 150,
                          baseColor: context.colors.onPrimaryContainer,
                          highlightColor: context.colors.primaryContainer,
                        )
                        : Text(
                          model.cardContent!.mileage,
                          style: context.textTheme.titleMedium?.copyWith(
                            color: context.colors.onPrimaryContainer,
                          ),
                        ),
                    model.summary != null
                        ? AnimatedFlipCounter(
                          prefix: "₹",
                          value: model.summary!.remaining.rupees,
                          duration: const Duration(milliseconds: 1000),
                          negativeSignDuration: const Duration(
                            milliseconds: 1000,
                          ),
                          textStyle: context.textTheme.headlineLarge?.copyWith(
                            letterSpacing: -1,
                            fontWeight: FontWeight.w700,
                            color: context.colors.onPrimaryContainer,
                          ),
                        )
                        : Text(
                          "--",
                          style: context.textTheme.headlineLarge?.copyWith(
                            letterSpacing: -1,
                            fontWeight: FontWeight.w700,
                            color: context.colors.onPrimaryContainer,
                          ),
                        ),
                  ],
                ),
              ),
              Column(
                children: [
                  PeriodToggle(
                    options: model.budgetPeriods,
                    current: model.period,
                    onChanged: _load,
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
                        model.cardContent == null
                            ? textLoading(
                              width: 130,
                              baseColor: context.colors.onErrorContainer,
                              highlightColor: context.colors.errorContainer,
                            )
                            : Text(
                              model.cardContent!.burned,
                              style: context.textTheme.titleMedium?.copyWith(
                                color: context.colors.onErrorContainer,
                              ),
                            ),
                        model.summary != null
                            ? AnimatedFlipCounter(
                              prefix: "₹",
                              value: model.summary!.spentToday.rupees,
                              duration: const Duration(milliseconds: 1000),
                              negativeSignDuration: const Duration(
                                milliseconds: 1000,
                              ),
                              textStyle: context.textTheme.headlineLarge
                                  ?.copyWith(
                                    letterSpacing: -1,
                                    fontWeight: FontWeight.w700,
                                    color: context.colors.onErrorContainer,
                                  ),
                            )
                            : Text(
                              "--",
                              style: context.textTheme.headlineLarge?.copyWith(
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
                        model.cardContent == null
                            ? textLoading(
                              width: 72,
                              baseColor: context.colors.onTertiaryContainer,
                              highlightColor: context.colors.tertiaryContainer,
                            )
                            : Text(
                              model.cardContent!.daily,
                              style: context.textTheme.titleMedium?.copyWith(
                                color: context.colors.onTertiaryContainer,
                              ),
                            ),
                        model.summary != null
                            ? AnimatedFlipCounter(
                              prefix: "₹",
                              value: model.summary!.dailyAverage.rupees,
                              duration: const Duration(milliseconds: 1000),
                              negativeSignDuration: const Duration(
                                milliseconds: 1000,
                              ),
                              textStyle: context.textTheme.headlineLarge
                                  ?.copyWith(
                                    letterSpacing: -1,
                                    fontWeight: FontWeight.w700,
                                    color: context.colors.onTertiaryContainer,
                                  ),
                            )
                            : Text(
                              "--",
                              style: context.textTheme.headlineLarge?.copyWith(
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
        if (model.summary != null && model.summary!.untrackedToday > Money.zero)
          Text(
            '${model.summary!.spentTodayTracked.toAmount} counts toward budget · '
            '${model.summary!.untrackedToday.toAmount} outside budget',
            style: context.textTheme.bodySmall?.copyWith(
              color: context.colors.onSurface.withValues(alpha: 0.6),
            ),
          ).phv(4, 8),
      ],
    ).phv(16, 0);
  }

  Widget textLoading({
    required double width,
    required Color baseColor,
    required Color highlightColor,
  }) {
    return Shimmer.fromColors(
      baseColor: baseColor.withValues(alpha: 0.5),
      highlightColor: highlightColor,
      direction: ShimmerDirection.ltr,
      child: Container(
        height: 24,
        width: width,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    );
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
