import 'package:flutter/material.dart';
import 'package:kuber/core/base/base_view.dart';
import 'package:kuber/core/enums/view_state.dart';
import 'package:kuber/core/extensions/context_extension.dart';
import 'package:kuber/product/components/ui/button_tab.dart';
import 'package:kuber/view/budget/budget.viewmodel.dart';
import 'package:kuber/view/home/widget/card.widget.dart';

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
            appBar: AppBar(title: Text('Budget')),
            body: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                model.state == ViewState.busy
                    ? const Center(child: CircularProgressIndicator())
                    : Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        model.budget == null
                            ? SizedBox.shrink()
                            : BudgetWidget(
                              funds: model.budget?.planned.toInt() ?? 0,
                              spentToday: model.budget?.spent.toInt() ?? 0,
                              dailyLimit:
                                  ((model.budget?.planned.toInt() ?? 0) -
                                      (model.budget?.spent.toInt() ?? 0)),
                            ),

                        ButtonsTabBar(
                          controller: _controller,
                          radius: 12,
                          contentCenter: true,
                          width: (context.width / 2) - 16,
                          physics: const ClampingScrollPhysics(),
                          backgroundColor:
                              Theme.of(context).colorScheme.surface,
                          unselectedBackgroundColor:
                              Theme.of(context).colorScheme.onPrimaryFixed,
                          unselectedLabelStyle: TextStyle(
                            fontSize: 14,
                            fontFamily: "Gabarito",
                            color:
                                Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                          labelStyle: const TextStyle(
                            fontFamily: "Gabarito",
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                          tabs: [
                            Tab(text: "This Month"),
                            Tab(text: "Past Budgets"),
                          ],
                        ),
                      ],
                    ),
              ],
            ),
          ),
    );
  }
}
