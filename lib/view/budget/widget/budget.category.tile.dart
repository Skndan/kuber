import 'package:flutter/material.dart';
import 'package:gradient_borders/box_borders/gradient_box_border.dart';
import 'package:kuber/core/extensions/context_extension.dart';
import 'package:kuber/core/extensions/string_extension.dart';
import 'package:kuber/core/extensions/widget_extension.dart';
import 'package:kuber/view/budget/budget.service.dart';

/// Created by Balaji Malathi on 4/28/2025 at 20:41.
class BudgetCategoryTile extends StatelessWidget {
  final CategoryWiseBudget cb;

  const BudgetCategoryTile({super.key, required this.cb});

  @override
  Widget build(BuildContext context) {
    var category = cb.category;
    var categoryIcon = category.icon;
    var catBudget = cb.categoryBudget;

    var percentile = ((catBudget.spent / catBudget.planned) * 100);

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              color: Color(category.color).withOpacity(0.2),
            ),
            child: Text(
              category.icon ?? '',
              style: context.textTheme.titleLarge?.copyWith(),
            ),
          ).pr(8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  category.name,
                  style: context.textTheme.bodyLarge?.copyWith(
                    color: context.colors.onSurface,
                    fontWeight: FontWeight.w600
                  ),
                ),
                Text(
                  "${catBudget.spent.ceil().toAmount} of ${catBudget.planned.ceil().toAmount}",
                  style: context.textTheme.bodyMedium?.copyWith(
                    color: context.colors.onSurface.withOpacity(0.5),
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 6, vertical: 0),
            decoration: BoxDecoration(
              color: getPercentColor(percentile).withOpacity(0.2),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text("${percentile.ceil()}%", style: context.textTheme.bodyMedium?.copyWith(color: getPercentColor(percentile)),),
          ),
        ],
      ),
    );
  }

  Color getPercentColor(double progress) {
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
