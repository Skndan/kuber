import 'package:drift_db_viewer/drift_db_viewer.dart';
import 'package:flutter/material.dart';
import 'package:kuber/core/base/base_view.dart';
import 'package:kuber/core/enums/view_state.dart';
import 'package:kuber/core/extensions/context_extension.dart';
import 'package:kuber/core/navigation/router_service.dart';
import 'package:kuber/product/components/ui/empty_state.dart';
import 'package:kuber/product/components/ui/page.scaffold.dart';
import 'package:kuber/view/budget/budget.service.dart';
import 'package:kuber/view/budget/budget.viewmodel.dart';
import 'package:kuber/view/budget/widget/budget.card.dart';
import 'package:kuber/view/budget/widget/category.sheet.dart';
import 'package:kuber/view/budget/widget/month.widget.dart';

import '../../../product/db/db.dart';
import 'budget.form.dart';


/// Created by Balaji Malathi on 4/26/2025 at 19:45.
class BudgetView extends StatefulWidget {
  const BudgetView({super.key});

  @override
  State<BudgetView> createState() => _BudgetViewState();
}

class _BudgetViewState extends State<BudgetView>
    with SingleTickerProviderStateMixin {
  late TabController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TabController(vsync: this, length: 2);
  }

  @override
  Widget build(BuildContext context) {
    return BaseView<BudgetViewModel>(
      onModelReady: (BudgetViewModel model) {
        model.setContext(context);
        model.init();
        model.getBudget(null);
      },
      builder:
          (context, model, child) => Scaffold(
            body:
                 PageScaffold(
                      title: 'Budgets(${model.budgetList.length})',
                      actions: [
                        IconButton(
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (context) => DriftDbViewer(db),
                              ),
                            );
                          },
                          icon: FlutterLogo(),
                        ),
                      ],
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          BudgetMonthNavigator(
                            onMonthChanged: (newMonth) async {
                              model.selectedDateTime = newMonth;
                              await model.getBudget(newMonth);
                            },
                          ),

                          model.state == ViewState.busy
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
                                RouterService.instance
                                    .pushTo(Routes.budgetForm)
                                    .then((value) => model.getBudget(null));
                              },
                              child: Text('Start Mindful Budgeting'),
                            ),
                          )
                              :
                          Expanded(
                            child: ListView.builder(
                              padding: context.paddingHighHorizontal,
                              itemCount: model.budgetList.length,
                              itemBuilder: (context, index) {
                                BudgetDetails budget = model.budgetList[index];
                                return BudgetCard(
                                  budget: budget,
                                  period: model.getPeriod(budget.budget),
                                  onAddCategory: () async {
                                    // Get the category wise budget and load the valuelistener
                                    await model.getCategoryWiseBudget(
                                      budget.categoryBudget ?? [],
                                    );

                                    await showEnhancedBottomSheet(
                                      budget,
                                      context,
                                      model,
                                    ).then((v){
                                      model.getBudget(null);
                                    });
                                  },
                                  onTap: () {
                                    // Budget Details
                                    RouterService.instance.pushTo(Routes.budgetDetail, data: {'budget': budget});

                                    // Navigator.push(
                                    //   context,
                                    //   MaterialPageRoute(
                                    //     builder:
                                    //         (context) => BudgetForm(
                                    //           budget:
                                    //               model
                                    //                   .budgetList[index]
                                    //                   .budget,
                                    //         ),
                                    //   ),
                                    // ).then((v) async {
                                    //   await model.getBudget(null);
                                    // });
                                  },
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
          ),
    );
  }
}
