import 'package:drift_db_viewer/drift_db_viewer.dart';
import 'package:flutter/material.dart';
import 'package:kuber/core/base/base_view.dart';
import 'package:kuber/core/enums/view_state.dart';
import 'package:kuber/core/navigation/router_service.dart';
import 'package:kuber/product/components/ui/page.scaffold.dart';
import 'package:kuber/view/budget/budget.viewmodel.dart';

import '../../product/components/ui/empty_state.dart';
import '../../product/db/db.dart';
import 'budget.card.dart';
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
        model.getBudget();
      },
      builder:
          (context, model, child) => Scaffold(
            appBar: model.budgetList.isEmpty ? AppBar(title: null) : null,
            body:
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
                              .then((value) => model.getBudget());
                        },
                        child: Text('Start Mindful Budgeting'),
                      ),
                    )
                    : PageScaffold(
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
                          Expanded(
                            child: ListView.builder(
                              padding: EdgeInsets.zero,
                              itemCount: model.budgetList.length,
                              itemBuilder:
                                  (context, index) => BudgetCard(
                                    budget: model.budgetList[index],
                                    onTap: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder:
                                              (context) => BudgetForm(
                                                budget:
                                                    model
                                                        .budgetList[index]
                                                        .budget,
                                              ),
                                        ),
                                      ).then((v) async {
                                        await model.getBudget();
                                      });
                                    },
                                  ),
                            ),
                          ),
                        ],
                      ),
                    ),
          ),
    );
  }
}
