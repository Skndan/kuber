import 'package:flutter/material.dart';
import 'package:kuber/core/extensions/context_extension.dart';
import 'package:kuber/core/extensions/string_extension.dart';
import 'package:kuber/features/budget/domain/budget_details.dart';
import 'package:kuber/features/budget/presentation/budget_progress_color.dart';

/// Created by Balaji Malathi on 4/28/2025 at 20:41.
class BudgetCategoryTile extends StatelessWidget {
  final CategoryWiseBudget cb;

  const BudgetCategoryTile({super.key, required this.cb});

  @override
  Widget build(BuildContext context) {
    var category = cb.category;
    var catBudget = cb.categoryBudget;

    var percentile = catBudget.spent.ratioOf(catBudget.planned) * 100;

    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          color: Color(category.color).withValues(alpha: 0.2),
        ),
        child: Text(
          category.icon,
          style: context.textTheme.titleLarge?.copyWith(),
        ),
      ),
      title: Text(
        category.name,
        style: context.textTheme.bodyLarge?.copyWith(
          color: context.colors.onSurface,
          fontWeight: FontWeight.w600,
        ),
      ),
      subtitle: Text(
        "${catBudget.spent.toWholeAmount} of ${catBudget.planned.toWholeAmount}",
        style: context.textTheme.bodyMedium?.copyWith(
          color: context.colors.onSurface.withValues(alpha: 0.5),
        ),
      ),
      trailing: Container(
        padding: EdgeInsets.symmetric(horizontal: 6, vertical: 0),
        decoration: BoxDecoration(
          color: getPercentColor(context, percentile).withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(
          "${percentile.ceil()}%",
          style: context.textTheme.bodyMedium?.copyWith(
            color: getPercentColor(context, percentile),
          ),
        ),
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      onTap: () {
        // RouterService.instance.pushTo(
        //   Routes.transactionDetail,
        //   data: {"transaction": transaction},
        // );
      },
    );
  }

  Color getPercentColor(BuildContext context, double progress) =>
      budgetProgressColor(context, progress / 100);
}
