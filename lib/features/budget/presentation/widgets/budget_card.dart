import 'package:flutter/material.dart';
import 'package:gradient_borders/box_borders/gradient_box_border.dart';
import 'package:kuber/core/extensions/context_extension.dart';
import 'package:kuber/core/money/money.dart';
import 'package:kuber/core/extensions/string_extension.dart';
import 'package:kuber/core/extensions/widget_extension.dart';
import 'package:kuber/product/components/ui/amount.widget.dart';
import 'package:kuber/product/components/ui/spacing.dart';
import 'package:kuber/product/db/schema/userBudget.schema.dart';
import 'package:kuber/features/budget/presentation/widgets/stack_widget.dart';
import 'package:solar_icons/solar_icons.dart';

import 'package:kuber/features/budget/presentation/period_items.dart';
import 'package:kuber/features/budget/domain/budget_details.dart';

/// Created by Balaji Malathi on 4/27/2025 at 16:19.
class BudgetCard extends StatelessWidget {
  final BudgetDetails budget;
  final VoidCallback onTap;
  final VoidCallback onAddCategory;
  final PeriodItem period;

  const BudgetCard({
    super.key,
    required this.budget,
    required this.onTap,
    required this.period,
    required this.onAddCategory,
  });

  @override
  Widget build(BuildContext context) {
    var ub = budget.userBudget;
    var b = budget.budget;

    var cb = budget.categoryBudget ?? [];

    var percent = (ub.spent.ratioOf(ub.planned) * 100).ceil();
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: context.colors.secondaryContainer,
          border: GradientBoxBorder(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [context.colors.outline, context.colors.outlineVariant],
            ),
            width: 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            b?.title ?? '',
                            style: context.textTheme.titleLarge,
                          ),
                        ],
                      ),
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
                      child: Text("${period.icon} ${period.name}"),
                    ),
                  ],
                ),
                Row(
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          SolarIconsBold.wallet,
                          color: context.colors.onSurface.withValues(
                            alpha: 0.5,
                          ),
                          size: 18,
                        ).pr(2),
                        AmountWidget(
                          amountString: ub.planned.toAmount,
                          mainTextStyle: context.textTheme.bodyLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                          subTextStyle: context.textTheme.bodySmall,
                        ),
                      ],
                    ),
                    Expanded(
                      child: Center(
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 0,
                          ),
                          decoration: BoxDecoration(
                            color: getProgressColor(
                              percent,
                            ).withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Text(
                            "$percent% used",
                            style: context.textTheme.bodyMedium?.copyWith(
                              color: getProgressColor(percent),
                            ),
                          ),
                        ),
                      ),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          SolarIconsBold.squareDoubleAltArrowDown,
                          color: context.colors.error.withValues(alpha: 0.5),
                          size: 18,
                        ).pr(2),
                        AmountWidget(
                          amountString: ub.spent.toAmount,
                          mainTextStyle: context.textTheme.bodyLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                          subTextStyle: context.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ].divide(Spacing.horizontal(16)),
                ),
                if (budget.untrackedSpent > Money.zero)
                  Text(
                    '${budget.untrackedSpent.toAmount} outside this budget',
                    style: context.textTheme.bodySmall?.copyWith(
                      color: context.colors.onSurface.withValues(alpha: 0.5),
                    ),
                  ),
              ].divide(Spacing.vertical(8)),
            ).pa(16),
            Divider(height: 1),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                WidgetStack(
                  itemSize: 36,
                  overlap: 10,
                  maxVisible: 5,
                  stackedWidgets: [
                    ...cb.map(
                      (c) => Stack(
                        children: [
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color:
                                  context.isDarkMode
                                      ? context.colors.secondaryContainer
                                      : Colors.white,
                              shape: BoxShape.circle,
                            ),
                          ),
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: Color(
                                c.category.color,
                              ).withValues(alpha: 0.5),
                              borderRadius: BorderRadius.circular(18),
                            ),
                            child: Center(
                              child: Text(
                                c.category.icon,
                                style: TextStyle(fontSize: 16),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  buildInfoWidget: (surplus, context) {
                    return Container(
                      width: 36,
                      height: 36,
                      padding: EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        color: context.colors.secondaryContainer,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: context.colors.onSecondaryContainer,
                          width: 2,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          '+$surplus',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: context.colors.onSecondaryContainer,
                          ),
                        ),
                      ),
                    );
                  },
                ).phv(16, 0),
                TextButton.icon(
                  onPressed: onAddCategory,
                  style: ButtonStyle(
                    minimumSize: WidgetStateProperty.all(const Size(120, 40)),
                  ),
                  label: Text("Set Categories"),
                  icon: Icon(Icons.add),
                ).pr(16),
              ],
            ).pb(0),
          ],
        ),
      ),
    );
  }

  Widget cont(BuildContext context, UserBudget ub) {
    return Container(
      padding: context.paddingNormalAll,
      decoration: BoxDecoration(
        color: context.colors.surfaceContainer,
        borderRadius: BorderRadius.circular(16),
        border: GradientBoxBorder(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [context.colors.outline, context.colors.outlineVariant],
          ),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Planned",
            style: context.textTheme.bodyMedium?.copyWith(
              color: context.colors.onSurface.withValues(alpha: 0.5),
            ),
          ),
          AmountWidget(
            amountString: ub.planned.toAmount,
            mainTextStyle: context.textTheme.bodyLarge?.copyWith(
              fontWeight: FontWeight.w800,
            ),
            subTextStyle: context.textTheme.bodySmall,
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
            child: Text("${period.icon} ${period.name}"),
          ),
        ],
      ),
    );
  }

  Color getProgressColor(int progress) {
    if (progress < 50) {
      return Colors.green;
    } else if (progress < 70) {
      return Colors.amber;
    } else if (progress < 90) {
      return Colors.orange;
    } else {
      return Colors.red;
    }
  }
}
