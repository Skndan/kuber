import 'package:kuber/core/base/base_state.dart';
import 'package:kuber/core/command/result.dart';
import 'package:kuber/features/budget/presentation/budget_detail_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import 'package:gradient_borders/box_borders/gradient_box_border.dart';
import 'package:intl/intl.dart';
import 'package:kuber/core/extensions/context_extension.dart';
import 'package:kuber/core/extensions/string_extension.dart';
import 'package:kuber/core/extensions/widget_extension.dart';
import 'package:kuber/product/components/ui/button_tab.dart';
import 'package:kuber/product/components/ui/empty_state.dart';
import 'package:kuber/product/components/ui/field_builder_widget.dart';
import 'package:kuber/product/components/ui/spacing.dart';
import 'package:kuber/product/db/schema/budget.schema.dart';
import 'package:kuber/product/db/schema/userBudget.schema.dart';
import 'package:kuber/features/budget/domain/budget_details.dart';
import 'package:kuber/features/budget/presentation/widgets/budget_category_tile.dart';
import 'package:kuber/features/budget/presentation/widgets/card_scaffold.dart';
import 'package:solar_icons/solar_icons.dart';

import 'package:kuber/product/components/ui/scrollhandle.widget.dart';
import 'package:kuber/features/budget/presentation/period_items.dart';

/// Created by Balaji Malathi on 4/28/2025 at 18:28.
class BudgetDetail extends StatefulWidget {
  final BudgetDetails budget;

  const BudgetDetail({super.key, required this.budget});

  @override
  State<BudgetDetail> createState() => _BudgetDetailState();
}

class _BudgetDetailState extends BaseState<BudgetDetail, BudgetDetailViewModel>
    with SingleTickerProviderStateMixin {
  late TabController _controller;

  Budget? b;
  late UserBudget ub;
  List<CategoryWiseBudget> cb = [];

  @override
  void initState() {
    super.initState();
    _controller = TabController(vsync: this, length: 2);

    b = widget.budget.budget;
    ub = widget.budget.userBudget;
    cb = widget.budget.categoryBudget ?? [];
  }

  PeriodItem getPeriod(String? period) {
    if (period == null) {
      return periodList.firstWhere((p) => p.value == 'monthly');
    }
    return periodList.firstWhere((p) => p.value == period);
  }

  String getDateRange(DateTime from, DateTime to) {
    final formatter = DateFormat('MMM d, yyyy');
    return '${formatter.format(from)} - ${formatter.format(to)}';
  }

  String getDaysLeft(DateTime from, DateTime to) {
    final difference = to.difference(from).inDays;
    return '$difference days left';
  }

  Color getProgressColor(double progress) {
    if (progress < 0.5) {
      return Colors.green;
    } else if (progress < 0.7) {
      return Colors.amber;
    } else if (progress < 0.9) {
      return Colors.orange;
    } else {
      return Colors.red;
    }
  }

  String getProgressEmoji(double progress) {
    if (progress < 0.5) {
      return '😁';
    } else if (progress < 0.7) {
      return '😊';
    } else if (progress < 0.9) {
      return '😢';
    } else {
      return '😬';
    }
  }

  @override
  Widget build(BuildContext context) {
    // Stats
    var total = ub.planned;
    var spent = ub.spent;
    var balance = (ub.planned - ub.spent);

    // Getting Date Range
    String dateRange = getDateRange(ub.startDate, ub.endDate);

    // Getting Period
    PeriodItem periodItem = getPeriod(b?.period);

    var periodIcon = periodItem.icon;
    var periodName = periodItem.name;

    // Get days left
    var daysLeft = getDaysLeft(ub.startDate, ub.endDate);

    // Get percentile
    var percent = ((spent / total) * 100).ceilToDouble();

    // Get Progress
    var progress = (percent / 100);

    // Get Allocated Budget
    var allocatedBudget = 0.0;

    for (var c in cb) {
      allocatedBudget += c.categoryBudget.planned;
    }

    final formKey = GlobalKey<FormBuilderState>();

    return Scaffold(
      appBar: AppBar(
        title: Text('Budget Overview'),
        actions: [
          IconButton(
            onPressed: () async {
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
                          child: FormBuilder(
                            key: formKey,
                            child: Column(
                              children: [
                                // Drag handle
                                ScrollHandle(),
                                Row(
                                  children: [
                                    Text(
                                      'Adjust Budget',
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
                                      onPressed:
                                          () => Navigator.of(context).pop(null),
                                    ),
                                  ],
                                ).phv(16, 8),

                                // Divider
                                const Divider(height: 1),

                                SingleChildScrollView(
                                  controller: scrollController,
                                  physics: const BouncingScrollPhysics(),
                                  padding: EdgeInsets.fromLTRB(16, 16, 16, 0),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      FieldBuilder(
                                        label: 'Budget Spent',
                                        child: FormBuilderTextField(
                                          name: 'spent',
                                          autofocus: true,
                                          decoration: const InputDecoration(
                                            hintText: 'Budget Spent',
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
                                          inputFormatters: [
                                            FilteringTextInputFormatter
                                                .digitsOnly,
                                            LengthLimitingTextInputFormatter(
                                              10,
                                            ),
                                          ],
                                          keyboardType: TextInputType.number,
                                          validator:
                                              FormBuilderValidators.compose([
                                                FormBuilderValidators.required(),
                                              ]),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                ElevatedButton(
                                  onPressed: () async {
                                    if (formKey.currentState
                                            ?.saveAndValidate() ??
                                        false) {
                                      FocusManager.instance.primaryFocus
                                          ?.unfocus();
                                      var formVal = formKey.currentState!.value;
                                      debugPrint(formVal.toString());

                                      var spent = formVal["spent"];

                                      Navigator.of(context).pop(spent);
                                    } else {
                                      debugPrint(
                                        formKey.currentState?.value.toString(),
                                      );
                                      debugPrint('validation failed');
                                    }
                                  },
                                  child: Text("Save"),
                                ).pa(16),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  );
                },
              ).then((value) async {
                if (value == null) {
                  return;
                }

                await model.updateSpent.execute((
                  userBudgetId: ub.id,
                  spent: value.toString(),
                ));
                final updated = model.updateSpent.result.valueOrNull;
                if (updated != null && mounted) {
                  setState(() => ub.spent = updated);
                }
              });
            },
            icon: Icon(SolarIconsBold.pen2),
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            padding: context.paddingHighAll,
            margin: context.paddingHighAll,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: GradientBoxBorder(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    context.colors.outline,
                    context.colors.outlineVariant,
                  ],
                ),
                width: 1,
              ),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          b?.title ?? 'My Budget',
                          style: Theme.of(
                            context,
                          ).textTheme.headlineSmall?.copyWith(
                            letterSpacing: -0.8,
                            fontWeight: FontWeight.w600,
                          ),
                        ).pb(4),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              SolarIconsBold.calendarMinimalistic,
                              color: context.colors.onSurface.withOpacity(0.5),
                              size: 20,
                            ).pr(4),
                            Text(
                              dateRange,
                              style: context.textTheme.bodyMedium?.copyWith(
                                color: context.colors.onSurface.withOpacity(
                                  0.5,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        border: GradientBoxBorder(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              context.colors.outline,
                              context.colors.outlineVariant,
                            ],
                          ),
                          width: 1,
                        ),
                      ),
                      child: Text("$periodIcon $periodName"),
                    ),
                  ],
                ),
                Row(
                  children: [
                    statCard(
                      title: 'Total Budget',
                      amount: total.round().toAmount,
                    ),
                    statCard(title: 'Spent', amount: spent.round().toAmount),
                    statCard(
                      title: 'Balance',
                      amount: balance.round().toAmount,
                    ),
                  ],
                ).phv(0, 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    topText(
                      '${getProgressEmoji(progress)} ${percent.round()}%',
                    ),
                    topText(daysLeft),
                  ],
                ),
                LinearProgressIndicator(
                  value: progress,
                  color: getProgressColor(progress),
                  minHeight: 16,
                  borderRadius: BorderRadius.circular(8),
                ).phv(0, 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    bottomText('${spent.round().toAmount} spent'),
                    bottomText('${total.round().toAmount} budget'),
                  ],
                ),
              ],
            ),
          ),

          ButtonsTabBar(
            controller: _controller,
            radius: 12,
            contentCenter: true,
            width: (context.width / 2) - 16,
            physics: const ClampingScrollPhysics(),
            backgroundColor: Theme.of(context).colorScheme.secondaryContainer,
            unselectedBackgroundColor:
                Theme.of(context).colorScheme.secondaryContainer,
            unselectedLabelStyle: TextStyle(
              fontSize: 14,
              fontFamily: "Gabarito",
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            labelStyle: TextStyle(
              fontFamily: "Gabarito",
              color: Theme.of(context).colorScheme.onSurface,
              fontWeight: FontWeight.w600,
            ),
            tabs: [Tab(text: "Categories"), Tab(text: "Analytics")],
          ),
          Expanded(
            child: TabBarView(
              controller: _controller,
              children: [
                cb.isEmpty
                    ? EmptyStateWidget(
                      asset: "assets/svg/illustrations/goal.svg",
                      title: "No Category-wise budget is set",
                      message: "No Category-wise budget is set",
                    )
                    : ListView.builder(
                      itemCount: cb.length,
                      padding: EdgeInsets.symmetric(vertical: 16),
                      itemBuilder: (context, index) {
                        CategoryWiseBudget cwb = cb[index];
                        return BudgetCategoryTile(cb: cwb);
                      },
                    ),
                ListView(
                  children: [
                    CardScaffold(
                      title: "Spending Insights",
                      description: "Key insights about your budget",
                      child: Container(
                        padding: context.paddingNormalVertical,
                        decoration: BoxDecoration(
                          color: context.colors.secondaryContainer,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          children: [
                            _row(
                              context,
                              "Total Categories",
                              cb.length.toString(),
                            ),
                            _row(
                              context,
                              "Allocated Budget",
                              allocatedBudget.ceil().toAmount,
                            ),
                            _row(context, "Total Spent", spent.ceil().toAmount),
                            _row(
                              context,
                              "Budget Utilization",
                              "${percent.round()}%",
                            ),
                          ].divide(Divider()),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _row(BuildContext context, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: context.textTheme.bodyLarge?.copyWith(
            color: context.colors.onSecondaryContainer,
            fontWeight: FontWeight.w500,
          ),
        ),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: context.textTheme.bodyLarge?.copyWith(
              color: context.colors.onSurface,
            ),
          ),
        ),
      ].divide(Spacing.horizontal(16)),
    ).phv(16, 8);
  }

  Widget statCard({required String title, required String amount}) {
    return Expanded(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: context.textTheme.bodySmall?.copyWith(
              color: context.colors.onSurface.withOpacity(0.5),
            ),
          ),
          Text(amount, style: context.textTheme.titleLarge),
        ],
      ),
    );
  }

  Widget topText(String data) {
    return Text(
      data,
      style: context.textTheme.bodyLarge?.copyWith(
        color: context.colors.onSurface,
      ),
    );
  }

  Widget bottomText(String data) {
    return Text(
      data,
      style: context.textTheme.bodyMedium?.copyWith(
        color: context.colors.onSurface.withOpacity(0.5),
      ),
    );
  }
}
