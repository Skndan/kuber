import 'package:kuber/core/money/money.dart';
import 'package:kuber/core/money/money_input_formatter.dart';
import 'package:flutter/material.dart';
import 'package:kuber/core/extensions/context_extension.dart';
import 'package:kuber/core/extensions/widget_extension.dart';
import 'package:kuber/product/components/ui/empty_state.dart';
import 'package:kuber/product/components/ui/scrollhandle.widget.dart';
import 'package:kuber/features/budget/domain/budget_details.dart';
import 'package:kuber/features/budget/presentation/budget_viewmodel.dart';

import 'package:kuber/product/db/schema/category.schema.dart';

/// Created by Balaji Malathi on 4/28/2025 at 18:11.

Future showEnhancedBottomSheet(
  BudgetDetails budget,
  BuildContext context,
  BudgetViewModel model,
) async {
  await showModalBottomSheet(
    context: context,
    useRootNavigator: true,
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
                    color: Colors.black.withValues(alpha: 0.2),
                    blurRadius: 10,
                    spreadRadius: 5,
                  ),
                ],
              ),
              child: Column(
                children: [
                  // Drag handle
                  ScrollHandle(),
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
                        child: ValueListenableBuilder<List<CategoryBudgetData>>(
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
                                Category category = model.categoryList[index];

                                final isSelected = selectedCategoryIds.contains(
                                  category.id,
                                );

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
                                  if (dd.budget > Money.zero) {
                                    planned = dd.budget.toInput;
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
                                                    Money.tryParse(s) ??
                                                    Money.zero;
                                                final newList = List<
                                                  CategoryBudgetData
                                                >.from(
                                                  model
                                                      .selectedCategories
                                                      .value,
                                                );

                                                newList.updateBudgetForCategory(
                                                  category: category,
                                                  newBudget: budgetAmount,
                                                );

                                                model.selectedCategories.value =
                                                    newList;
                                              },
                                              keyboardType:
                                                  const TextInputType.numberWithOptions(
                                                    decimal: true,
                                                  ),
                                              inputFormatters: [
                                                MoneyInputFormatter(),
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
                                      color: Color(category.color).withValues(
                                        alpha: isSelected ? 0.4 : 0.2,
                                      ),
                                    ),
                                    child: Text(
                                      category.icon,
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
                                      _toggleCategorySelection(category, model);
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
                                          ).withValues(alpha: 0.1)
                                          : null,
                                );
                              },
                            );
                          },
                        ),
                      ),
                  ElevatedButton(
                    onPressed: () async {
                      await model.saveCategories.execute(budget);
                      if (!context.mounted) return;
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
  ).then((value) => model.loadBudgets.execute(null));
}

void _toggleCategorySelection(Category category, BudgetViewModel model) {
  final newList = List<CategoryBudgetData>.from(model.selectedCategories.value);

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
        budget: Money.zero, // Default budget value
      ),
    );
  }

  model.selectedCategories.value = newList;
}
