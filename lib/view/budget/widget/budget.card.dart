import 'package:flutter/material.dart';
import 'package:gradient_borders/box_borders/gradient_box_border.dart';
import 'package:kuber/core/enums/app_theme.dart';
import 'package:kuber/core/extensions/context_extension.dart';
import 'package:kuber/core/extensions/string_extension.dart';
import 'package:kuber/core/extensions/widget_extension.dart';
import 'package:kuber/core/notifier/theme_notifier.dart';
import 'package:kuber/product/components/ui/amount.widget.dart';
import 'package:kuber/view/budget/budget.viewmodel.dart';
import 'package:kuber/view/budget/widget/stack.widget.dart';
import 'package:provider/provider.dart';

import '../budget.model.dart';
import '../budget.service.dart';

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

    var theme = context.watch<ThemeNotifier>().currentThemeEnum;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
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
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "${period.icon} ${period.name}",
                  style: context.textTheme.titleMedium?.copyWith(
                    color: context.colors.onSurface.withOpacity(0.5),
                  ),
                ).phv(0, 8),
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
                    AmountWidget(
                      amountString: ub.planned.toAmount,
                      mainTextStyle: context.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                      subTextStyle: context.textTheme.titleSmall,
                    ),
                  ],
                ),
              ],
            ).phv(16, 8),
            Divider(),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                WidgetStack(
                  itemSize: 36,
                  overlap: 20,
                  maxVisible: 6,
                  stackedWidgets: [
                    ...cb.map(
                      (c) => Stack(
                        children: [
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: theme == AppThemes.dark ?  context.colors.secondaryContainer : Colors.white,
                              shape: BoxShape.circle,
                            ),
                          ),
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: Color(c.category.color).withOpacity(0.5),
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
            ).pb(12),
          ],
        ),
      ),
    );
  }
}
