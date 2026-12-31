import 'package:kuber/features/budget/domain/budget_period.dart';
import 'package:kuber/core/money/money.dart';
import 'package:flutter/material.dart';
import 'package:gradient_borders/box_borders/gradient_box_border.dart';
import 'package:intl/intl.dart';
import 'package:kuber/core/extensions/context_extension.dart';
import 'package:kuber/core/extensions/string_extension.dart';
import 'package:kuber/core/extensions/widget_extension.dart';
import 'package:kuber/product/components/ui/button_tab.dart';
import 'package:kuber/product/components/ui/empty_state.dart';
import 'package:kuber/product/components/ui/spacing.dart';
import 'package:kuber/product/db/schema/budget.schema.dart';
import 'package:kuber/product/db/schema/userBudget.schema.dart';
import 'package:kuber/features/budget/domain/budget_details.dart';
import 'package:kuber/features/budget/presentation/widgets/budget_category_tile.dart';
import 'package:kuber/features/budget/presentation/widgets/card_scaffold.dart';
import 'package:solar_icons/solar_icons.dart';

import 'package:kuber/features/budget/presentation/period_items.dart';

/// Created by Balaji Malathi on 4/28/2025 at 18:28.
class BudgetDetail extends StatefulWidget {
  final BudgetDetails budget;

  const BudgetDetail({super.key, required this.budget});

  @override
  State<BudgetDetail> createState() => _BudgetDetailState();
}

class _BudgetDetailState extends State<BudgetDetail>
    with SingleTickerProviderStateMixin {
  late TabController _controller;

  Budget? b;
  late UserBudget ub;
  List<CategoryWiseBudget> cb = [];
  late Money untracked;

  @override
  void initState() {
    super.initState();
    _controller = TabController(vsync: this, length: 2);

    b = widget.budget.budget;
    ub = widget.budget.userBudget;
    cb = widget.budget.categoryBudget ?? [];
    untracked = widget.budget.untrackedSpent;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  PeriodItem getPeriod(String? period) {
    if (period == null) {
      return periodList.firstWhere((p) => p.value == 'monthly');
    }
    return periodList.firstWhere((p) => p.value == period);
  }

  String getDateRange(DateTime from, DateTime to) {
    final formatter = DateFormat('MMM d, yyyy');
    return '${formatter.format(from)} - ${formatter.format(to)}';
  }

  String getDaysLeft(DateTime from, DateTime to) {
    final now = DateTime.now();
    if (startOfDay(now).isAfter(to)) return '0 days left';
    return '${daysLeft(now.isBefore(from) ? from : now, to)} days left';
  }

  Color getProgressColor(double progress) {
    if (progress < 0.5) {
      return Colors.green;
    } else if (progress < 0.7) {
      return Colors.amber;
    } else if (progress < 0.9) {
      return Colors.orange;
    } else {
      return Colors.red;
    }
  }

  String getProgressEmoji(double progress) {
    if (progress < 0.5) {
      return '😁';
    } else if (progress < 0.7) {
      return '😊';
    } else if (progress < 0.9) {
      return '😢';
    } else {
      return '😬';
    }
  }

  @override
  Widget build(BuildContext context) {
    // Stats
    var total = ub.planned;
    var spent = ub.spent;
    var balance = (ub.planned - ub.spent);

    // Getting Date Range
    String dateRange = getDateRange(ub.startDate, ub.endDate);

    // Getting Period
    PeriodItem periodItem = getPeriod(b?.period);

    var periodIcon = periodItem.icon;
    var periodName = periodItem.name;

    // Get days left
    var daysLeft = getDaysLeft(ub.startDate, ub.endDate);

    // Get percentile
    var percent = (spent.ratioOf(total) * 100).ceilToDouble();

    // Get Progress
    var progress = (percent / 100);

    // Get Allocated Budget
    var allocatedBudget = Money.zero;

    for (var c in cb) {
      allocatedBudget += c.categoryBudget.planned;
    }

    return Scaffold(
      appBar: AppBar(title: Text('Budget Overview')),
      body: Column(
        children: [
          Container(
            padding: context.paddingHighAll,
            margin: context.paddingHighAll,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: GradientBoxBorder(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    context.colors.outline,
                    context.colors.outlineVariant,
                  ],
                ),
                width: 1,
              ),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          b?.title ?? 'My Budget',
                          style: Theme.of(
                            context,
                          ).textTheme.headlineSmall?.copyWith(
                            letterSpacing: -0.8,
                            fontWeight: FontWeight.w600,
                          ),
                        ).pb(4),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              SolarIconsBold.calendarMinimalistic,
                              color: context.colors.onSurface.withValues(
                                alpha: 0.5,
                              ),
                              size: 20,
                            ).pr(4),
                            Text(
                              dateRange,
                              style: context.textTheme.bodyMedium?.copyWith(
                                color: context.colors.onSurface.withValues(
                                  alpha: 0.5,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        border: GradientBoxBorder(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              context.colors.outline,
                              context.colors.outlineVariant,
                            ],
                          ),
                          width: 1,
                        ),
                      ),
                      child: Text("$periodIcon $periodName"),
                    ),
                  ],
                ),
                Row(
                  children: [
                    statCard(
                      title: 'Total Budget',
                      amount: total.toWholeAmount,
                    ),
                    statCard(title: 'Spent', amount: spent.toWholeAmount),
                    statCard(title: 'Balance', amount: balance.toWholeAmount),
                  ],
                ).phv(0, 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    topText(
                      '${getProgressEmoji(progress)} ${percent.round()}%',
                    ),
                    topText(daysLeft),
                  ],
                ),
                LinearProgressIndicator(
                  value: progress,
                  color: getProgressColor(progress),
                  minHeight: 16,
                  borderRadius: BorderRadius.circular(8),
                ).phv(0, 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    bottomText('${spent.toWholeAmount} spent'),
                    bottomText('${total.toWholeAmount} budget'),
                  ],
                ),
                if (untracked > Money.zero)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: bottomText(
                      '${untracked.toWholeAmount} outside this budget',
                    ),
                  ).pt(8),
              ],
            ),
          ),

          ButtonsTabBar(
            controller: _controller,
            radius: 12,
            contentCenter: true,
            width: (context.width / 2) - 16,
            physics: const ClampingScrollPhysics(),
            backgroundColor: Theme.of(context).colorScheme.primaryFixed,
            unselectedBackgroundColor:
                Theme.of(context).colorScheme.secondaryContainer,
            unselectedLabelStyle: TextStyle(
              fontSize: 14,
              fontFamily: "Gabarito",
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            labelStyle: TextStyle(
              fontFamily: "Gabarito",
              color: Theme.of(context).colorScheme.onPrimaryFixed,
              fontWeight: FontWeight.w600,
            ),
            tabs: [Tab(text: "Categories"), Tab(text: "Analytics")],
          ),
          Expanded(
            child: TabBarView(
              controller: _controller,
              children: [
                cb.isEmpty
                    ? EmptyStateWidget(
                      asset: "assets/svg/illustrations/goal.svg",
                      title: "No Category-wise budget is set",
                      message: "No Category-wise budget is set",
                    )
                    : ListView.builder(
                      itemCount: cb.length + (untracked > Money.zero ? 1 : 0),
                      padding: EdgeInsets.symmetric(vertical: 16),
                      itemBuilder: (context, index) {
                        if (index == cb.length) {
                          return ListTile(
                            leading: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(8),
                                color: context.colors.outline.withValues(
                                  alpha: 0.2,
                                ),
                              ),
                              child: const Text('📦'),
                            ),
                            title: Text(
                              'Outside this budget',
                              style: context.textTheme.bodyLarge?.copyWith(
                                color: context.colors.onSurface,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Text(
                              '${untracked.toWholeAmount} spent',
                              style: context.textTheme.bodyMedium?.copyWith(
                                color: context.colors.onSurface.withValues(
                                  alpha: 0.5,
                                ),
                              ),
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          );
                        }
                        CategoryWiseBudget cwb = cb[index];
                        return BudgetCategoryTile(cb: cwb);
                      },
                    ),
                ListView(
                  children: [
                    CardScaffold(
                      title: "Spending Insights",
                      description: "Key insights about your budget",
                      child: Container(
                        padding: context.paddingNormalVertical,
                        decoration: BoxDecoration(
                          color: context.colors.secondaryContainer,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          children: [
                            _row(
                              context,
                              "Total Categories",
                              cb.length.toString(),
                            ),
                            _row(
                              context,
                              "Allocated Budget",
                              allocatedBudget.toWholeAmount,
                            ),
                            _row(context, "Total Spent", spent.toWholeAmount),
                            if (untracked > Money.zero)
                              _row(
                                context,
                                "Outside this budget",
                                untracked.toWholeAmount,
                              ),
                            _row(
                              context,
                              "Budget Utilization",
                              "${percent.round()}%",
                            ),
                          ].divide(Divider()),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _row(BuildContext context, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: context.textTheme.bodyLarge?.copyWith(
            color: context.colors.onSecondaryContainer,
            fontWeight: FontWeight.w500,
          ),
        ),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: context.textTheme.bodyLarge?.copyWith(
              color: context.colors.onSurface,
            ),
          ),
        ),
      ].divide(Spacing.horizontal(16)),
    ).phv(16, 8);
  }

  Widget statCard({required String title, required String amount}) {
    return Expanded(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: context.textTheme.bodySmall?.copyWith(
              color: context.colors.onSurface.withValues(alpha: 0.5),
            ),
          ),
          Text(amount, style: context.textTheme.titleLarge),
        ],
      ),
    );
  }

  Widget topText(String data) {
    return Text(
      data,
      style: context.textTheme.bodyLarge?.copyWith(
        color: context.colors.onSurface,
      ),
    );
  }

  Widget bottomText(String data) {
    return Text(
      data,
      style: context.textTheme.bodyMedium?.copyWith(
        color: context.colors.onSurface.withValues(alpha: 0.5),
      ),
    );
  }
}
