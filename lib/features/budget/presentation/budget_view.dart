import 'package:go_router/go_router.dart';
import 'package:kuber/app/router/routes.dart';
import 'package:flutter/material.dart';
import 'package:kuber/core/base/base_state.dart';
import 'package:kuber/core/extensions/widget_extension.dart';
import 'package:kuber/product/components/ui/empty_state.dart';
import 'package:kuber/product/components/ui/spacing.dart';
import 'package:kuber/features/budget/domain/budget_details.dart';
import 'package:kuber/features/budget/presentation/budget_viewmodel.dart';
import 'package:kuber/features/budget/presentation/widgets/budget_card.dart';
import 'package:kuber/features/budget/presentation/widgets/category_sheet.dart';
import 'package:kuber/features/budget/presentation/widgets/month_widget.dart';

/// Created by Balaji Malathi on 4/26/2025 at 19:45.
class BudgetView extends StatefulWidget {
  const BudgetView({super.key});

  @override
  State<BudgetView> createState() => _BudgetViewState();
}

class _BudgetViewState extends BaseState<BudgetView, BudgetViewModel>
    with SingleTickerProviderStateMixin {
  late TabController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TabController(vsync: this, length: 2);
    model.loadBudgets.execute(null);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton:
          model.budgetList.isEmpty
              ? null
              : FloatingActionButton(
                onPressed: () {
                  context.push(Routes.budgetForm)
                      .then((value) => model.loadBudgets.execute(null));
                },
                child: Icon(Icons.add),
              ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Budgets(${model.budgetList.length})',
            style: Theme.of(
              context,
            ).textTheme.headlineMedium?.copyWith(
              letterSpacing: -0.8,
              fontWeight: FontWeight.w600,
            ),
          ).pltrb(16, 16, 16, 0),
          BudgetMonthNavigator(
            onMonthChanged: (newMonth) async {
              model.selectedDateTime = newMonth;
              await model.loadBudgets.execute(newMonth);
            },
          ),

          model.loadBudgets.running
              ? const Center(child: CircularProgressIndicator())
              : model.budgetList.isEmpty
              ? EmptyStateWidget(
                asset: 'assets/svg/illustrations/goal.svg',
                title: "No Conscious Budgets",
                message:
                    "Create intentional spending plans aligned with your values and goals",
                ratio: 1.5,
                action: ElevatedButton(
                  onPressed: () {
                    context.push(Routes.budgetForm)
                        .then((value) => model.loadBudgets.execute(null));
                  },
                  child: Text('Start Mindful Budgeting'),
                ),
              )
              : Expanded(
                child: ListView.separated(
                  itemCount: model.budgetList.length,
                  padding: EdgeInsets.fromLTRB(16, 0, 16, 82),
                  itemBuilder: (context, index) {
                    BudgetDetails budget = model.budgetList[index];
                    return BudgetCard(
                      budget: budget,
                      period: model.getPeriod(budget.budget),
                      onAddCategory: () async {
                        // Get the category wise budget and load the valuelistener
                        model.selectCategories(
                          budget.categoryBudget ?? [],
                        );

                        await showEnhancedBottomSheet(
                          budget,
                          context,
                          model,
                        ).then((v) {
                          model.loadBudgets.execute(null);
                        });
                      },
                      onTap: () {
                        // Budget Details
                        context.push(Routes.budgetDetail, extra: budget)
                            .then((value) {
                              model.loadBudgets.execute(null);
                            });
                      },
                    );
                  },
                  separatorBuilder:
                      (context, index) => Spacing.vertical(16),
                ),
              ),
        ],
      ),
    );
  }
}
