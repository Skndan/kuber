import 'package:drift_db_viewer/drift_db_viewer.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:kuber/core/base/base_view.dart';
import 'package:kuber/core/enums/view_state.dart';
import 'package:kuber/core/extensions/context_extension.dart';
import 'package:kuber/core/extensions/widget_extension.dart';
import 'package:kuber/core/navigation/router_service.dart';
import 'package:kuber/product/components/ui/empty_state.dart';
import 'package:kuber/product/components/ui/page.scaffold.dart';
import 'package:kuber/view/budget/budget.service.dart';
import 'package:kuber/view/budget/budget.viewmodel.dart';
import 'package:kuber/view/budget/widget/budget.card.dart';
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
                          BudgetMonthNavigator(
                            onMonthChanged: (newMonth) {
                              // setState(() {
                              //   _currentMonth = newMonth;
                              // });
                              // Fetch budgets for the new month
                              // _loadBudgetsForMonth(newMonth);
                            },
                          ),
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

                                    showEnhancedBottomSheet(
                                      budget,
                                      context,
                                      model,
                                    );
                                  },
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

  Future showEnhancedBottomSheet(
    BudgetDetails budget,
    BuildContext context,
    BudgetViewModel model,
  ) async {
   await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return GestureDetector(
          onTap: () {}, // Prevents dismiss when tapping on sheet
          behavior: HitTestBehavior.opaque,
          child: DraggableScrollableSheet(
            snap: true,
            // Snap to initial size when released
            snapSizes: const [0.4, 0.7],
            // Snap points
            expand: false,
            initialChildSize: 0.6,
            minChildSize: 0.3,
            maxChildSize: 0.9,
            builder: (context, scrollController) {
              return Container(
                decoration: BoxDecoration(
                  color: Theme.of(context).scaffoldBackgroundColor,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(20),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 10,
                      spreadRadius: 5,
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    // Drag handle
                    ScrollHandle(),
                    // Header
                    // Text(
                    //   'Categories(${data.length})',
                    //   style: Theme.of(
                    //     context,
                    //   ).textTheme.headlineMedium?.copyWith(
                    //     letterSpacing: -0.8,
                    //     fontWeight: FontWeight.w600,
                    //   ),
                    // ).pa(16),
                    Row(
                      children: [
                        Text(
                          'Categories',
                          style: Theme.of(
                            context,
                          ).textTheme.headlineSmall?.copyWith(
                            letterSpacing: -0.8,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const Spacer(),
                        IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ],
                    ).phv(16, 8),

                    // Divider
                    const Divider(height: 1),

                    // Scrollable content
                    model.categoryList.isEmpty
                        ? SingleChildScrollView(
                          controller: scrollController,
                          physics: const BouncingScrollPhysics(),
                          child: EmptyStateWidget(
                            asset: "assets/svg/illustrations/goal.svg",
                            title: "No Categories",
                            message:
                                "Organize your student expenses like food, transport, and study materials",
                          ),
                        )
                        : Expanded(
                          child: ValueListenableBuilder<
                            List<CategoryBudgetData>
                          >(
                            valueListenable: model.selectedCategories,
                            builder: (context, selected, _) {
                              final selectedCategoryIds =
                                  selected
                                      .map((cbd) => cbd.categoryData.id)
                                      .toSet();

                              return ListView.builder(
                                controller: scrollController,
                                physics: const BouncingScrollPhysics(),
                                itemCount: model.categoryList.length,
                                padding: EdgeInsets.only(
                                  top: 16,
                                  bottom: context.height * 0.2,
                                ),
                                itemBuilder: (context, index) {
                                  CategoryData category =
                                      model.categoryList[index];

                                  final isSelected = selectedCategoryIds
                                      .contains(category.id);

                                  String? planned;

                                  if (isSelected) {
                                    var dd =
                                        model.selectedCategories.value
                                            .where(
                                              (e) =>
                                                  e.categoryData.id ==
                                                  category.id,
                                            )
                                            .first;
                                    if (dd.budget >= 0) {
                                      planned = dd.budget.toString();
                                    }
                                  }

                                  return ListTile(
                                    title: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.center,
                                      children: [
                                        Expanded(
                                          flex: 1,
                                          child: Text(category.name),
                                        ),
                                        isSelected
                                            ? Expanded(
                                              flex: 1,
                                              child: TextFormField(
                                                initialValue: planned,
                                                decoration: InputDecoration(
                                                  hintText: "Category Budget",
                                                  prefixIcon: Icon(
                                                    Icons.currency_rupee,
                                                  ),
                                                  prefixIconConstraints:
                                                      BoxConstraints(
                                                        minHeight: 48,
                                                        minWidth: 36,
                                                        maxHeight: 48,
                                                        maxWidth: 36,
                                                      ),
                                                ),
                                                onChanged: (s) {
                                                  final budgetAmount =
                                                      double.tryParse(s) ?? 0.0;
                                                  final newList = List<
                                                    CategoryBudgetData
                                                  >.from(
                                                    model
                                                        .selectedCategories
                                                        .value,
                                                  );

                                                  newList
                                                      .updateBudgetForCategory(
                                                        category: category,
                                                        newBudget: budgetAmount,
                                                      );

                                                  model
                                                      .selectedCategories
                                                      .value = newList;
                                                },
                                                keyboardType:
                                                    TextInputType.number,
                                                inputFormatters: [
                                                  FilteringTextInputFormatter
                                                      .digitsOnly,
                                                  LengthLimitingTextInputFormatter(
                                                    6,
                                                  ),
                                                ],
                                              ),
                                            )
                                            : SizedBox.shrink(),
                                      ],
                                    ),
                                    leading: Container(
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(8),
                                        color: Color(
                                          category.color,
                                        ).withOpacity(isSelected ? 0.4 : 0.2),
                                      ),
                                      child: Text(
                                        category.icon ?? '',
                                        style: context.textTheme.titleLarge
                                            ?.copyWith(
                                              color:
                                                  isSelected
                                                      ? Colors.white
                                                      : null,
                                            ),
                                      ),
                                    ),
                                    trailing: Checkbox(
                                      value: isSelected,
                                      onChanged: (bool? value) {
                                        _toggleCategorySelection(
                                          category,
                                          model,
                                        );
                                      },
                                    ),
                                    onTap:
                                        () => _toggleCategorySelection(
                                          category,
                                          model,
                                        ),
                                    tileColor:
                                        isSelected
                                            ? Color(
                                              category.color,
                                            ).withOpacity(0.1)
                                            : null,
                                  );
                                },
                              );
                            },
                          ),
                        ),
                    ElevatedButton(
                      onPressed: () async {
                        await model.saveSelectedCategories(budget);
                        Navigator.of(context).pop();
                      },
                      child: Text("Save"),
                    ).pa(16),
                  ],
                ),
              );
            },
          ),
        );
      },
    ).then((value) => model.getBudget());
  }

  void _toggleCategorySelection(CategoryData category, model) {
    final newList = List<CategoryBudgetData>.from(
      model.selectedCategories.value,
    );

    // Check if category already exists in selected list
    final existingIndex = newList.indexWhere(
      (cbd) => cbd.categoryData.id == category.id,
    );

    if (existingIndex != -1) {
      // Remove if exists
      newList.removeAt(existingIndex);
    } else {
      // Add with default budget if doesn't exist
      newList.add(
        CategoryBudgetData(
          categoryData: category,
          budget: 0.0, // Default budget value
        ),
      );
    }

    model.selectedCategories.value = newList;
  }
}

class ScrollHandle extends StatelessWidget {
  const ScrollHandle({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Center(
        child: Container(
          width: 60,
          height: 5,
          decoration: BoxDecoration(
            color: Colors.grey[400],
            borderRadius: BorderRadius.circular(2.5),
          ),
        ),
      ),
    );
  }
}
