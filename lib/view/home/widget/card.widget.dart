import 'package:flutter/material.dart';
import 'package:kuber/core/base/base_view.dart';
import 'package:kuber/core/enums/view_state.dart';
import 'package:kuber/core/extensions/context_extension.dart';
import 'package:kuber/core/extensions/widget_extension.dart';
import 'package:kuber/product/package/animated_flipper_counter.dart';
import 'package:kuber/view/home/widget/card.viewmodel.dart';
import 'package:kuber/view/home/widget/period.widget.dart';
import 'package:shimmer/shimmer.dart';

/// Created by Balaji Malathi on 4/20/2025 at 11:30.
class CardWidget extends StatefulWidget {
  @override
  State<CardWidget> createState() => _CardWidgetState();
}

class _CardWidgetState extends State<CardWidget> {
  @override
  Widget build(BuildContext context) {
    return BaseView<CardViewModel>(
      onModelReady: (CardViewModel model) {
        model.setContext(context);
        model.init();
        model.getCardDetails(model.period);
      },
      builder:
          (context, model, child) => Column(
            children: [
              // FloatingActionButton(
              //   onPressed: () {
              //     model.getCardDetails('monthly');
              //   },
              // ),
              Container(
                height: 105,
                decoration: BoxDecoration(
                  color: context.colors.primaryContainer,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(16),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          model.state == ViewState.busy
                              ? textLoading(
                                width: 150,
                                baseColor: context.colors.onPrimaryContainer,
                                highlightColor: context.colors.primaryContainer,
                              )
                              : Text(
                                model.cardContent.mileage,
                                style: context.textTheme.titleMedium?.copyWith(
                                  color: context.colors.onPrimaryContainer,
                                ),
                              ),
                          model.budgetAvailable
                              ? AnimatedFlipCounter(
                                prefix: "₹",
                                value: model.remaining,
                                duration: const Duration(milliseconds: 1000),
                                negativeSignDuration: const Duration(
                                  milliseconds: 1000,
                                ),
                                textStyle: context.textTheme.headlineLarge
                                    ?.copyWith(
                                      letterSpacing: -1,
                                      fontWeight: FontWeight.w700,
                                      color: context.colors.onPrimaryContainer,
                                    ),
                              )
                              : Text(
                                "--",
                                style: context.textTheme.headlineLarge
                                    ?.copyWith(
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
                          initialValue: 'Monthly',
                          onChanged: (value) async {
                            await model.analyzeUserBudget(value.toLowerCase());
                          },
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
                              model.state == ViewState.busy
                                  ? textLoading(
                                    width: 130,
                                    baseColor: context.colors.onErrorContainer,
                                    highlightColor:
                                        context.colors.errorContainer,
                                  )
                                  : Text(
                                    model.cardContent.burned,
                                    style: context.textTheme.titleMedium
                                        ?.copyWith(
                                          color:
                                              context.colors.onErrorContainer,
                                        ),
                                  ),
                              model.budgetAvailable
                                  ? AnimatedFlipCounter(
                                    prefix: "₹",
                                    value: model.spentToday,
                                    duration: const Duration(
                                      milliseconds: 1000,
                                    ),
                                    negativeSignDuration: const Duration(
                                      milliseconds: 1000,
                                    ),
                                    textStyle: context.textTheme.headlineLarge
                                        ?.copyWith(
                                          letterSpacing: -1,
                                          fontWeight: FontWeight.w700,
                                          color:
                                              context.colors.onErrorContainer,
                                        ),
                                  )
                                  : Text(
                                    "--",
                                    style: context.textTheme.headlineLarge
                                        ?.copyWith(
                                          letterSpacing: -1,
                                          fontWeight: FontWeight.w700,
                                          color:
                                              context.colors.onErrorContainer,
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
                              model.state == ViewState.busy
                                  ? textLoading(
                                    width: 72,
                                    baseColor:
                                        context.colors.onTertiaryContainer,
                                    highlightColor:
                                        context.colors.tertiaryContainer,
                                  )
                                  : Text(
                                    model.cardContent.daily,
                                    style: context.textTheme.titleMedium
                                        ?.copyWith(
                                          color:
                                              context
                                                  .colors
                                                  .onTertiaryContainer,
                                        ),
                                  ),
                              model.budgetAvailable
                                  ? AnimatedFlipCounter(
                                    prefix: "₹",
                                    value: model.dailyAvg,
                                    duration: const Duration(
                                      milliseconds: 1000,
                                    ),
                                    negativeSignDuration: const Duration(
                                      milliseconds: 1000,
                                    ),
                                    textStyle: context.textTheme.headlineLarge
                                        ?.copyWith(
                                          letterSpacing: -1,
                                          fontWeight: FontWeight.w700,
                                          color:
                                              context
                                                  .colors
                                                  .onTertiaryContainer,
                                        ),
                                  )
                                  : Text(
                                    "--",
                                    style: context.textTheme.headlineLarge
                                        ?.copyWith(
                                          letterSpacing: -1,
                                          fontWeight: FontWeight.w700,
                                          color:
                                              context
                                                  .colors
                                                  .onTertiaryContainer,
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
          ).phv(16, 0),
    );
  }

  Widget textLoading({
    required double width,
    required Color baseColor,
    required Color highlightColor,
  }) {
    return Shimmer.fromColors(
      baseColor: baseColor.withOpacity(0.5),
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
