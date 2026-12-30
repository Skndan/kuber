import 'package:flutter/material.dart';
import 'package:kuber/product/db/schema/budget.schema.dart';

/// Shows [child] while [budgets] is empty.
class BudgetCallout extends StatelessWidget {
  const BudgetCallout({super.key, required this.budgets, required this.child});

  final Stream<List<Budget>> budgets;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Budget>>(
      stream: budgets,
      builder: (context, snapshot) {
        if (snapshot.hasError) return const SizedBox();
        return (snapshot.data?.isEmpty ?? true) ? child : const SizedBox();
      },
    );
  }
}
