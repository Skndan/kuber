import 'package:flutter/material.dart';
import 'package:kuber/core/extensions/context_extension.dart';
import 'package:kuber/core/extensions/string_extension.dart';
import 'package:kuber/core/extensions/widget_extension.dart';
import 'package:kuber/product/components/ui/amount.widget.dart';
import 'package:kuber/view/budget/budget.form.dart';

import 'budget.service.dart';

/// Created by Balaji Malathi on 4/27/2025 at 16:19.
class BudgetCard extends StatelessWidget {
  final BudgetDetails budget;
  final VoidCallback onTap;
  const BudgetCard({super.key, required this.budget, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Card(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AmountWidget(amountString: budget.userBudget.planned.toAmount, mainTextStyle: context.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800), subTextStyle: context.textTheme.titleLarge,),
            Text(budget.budget?.id.toString() ?? '', style: context.textTheme.titleLarge,),
            Text(budget.budget?.title ?? '', style: context.textTheme.titleLarge,),
            Text(budget.userBudget.planned.toAmount, style: context.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),),
            Text(budget.userBudget.spent.toAmount, style: context.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),),
          ],
        ).pa(16),
      ),
    );
  }
}
