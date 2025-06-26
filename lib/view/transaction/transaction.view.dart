import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_sticky_header/flutter_sticky_header.dart';
import 'package:intl/intl.dart';
import 'package:kuber/core/base/base_view.dart';
import 'package:kuber/core/extensions/context_extension.dart';
import 'package:kuber/core/extensions/string_extension.dart';
import 'package:kuber/core/extensions/widget_extension.dart';
import 'package:kuber/product/components/ui/empty_state.dart';
import 'package:kuber/product/components/ui/field_builder_widget.dart';
import 'package:kuber/product/components/ui/spacing.dart';
import 'package:kuber/product/db/db.dart';
import 'package:kuber/view/transaction/transaction.form.dart';
import 'package:kuber/view/transaction/transaction.tile.dart';
import 'package:kuber/view/transaction/transaction.viewmodel.dart';
import 'package:solar_icons/solar_icons.dart';
import 'package:toastification/toastification.dart';

import '../../core/enums/view_state.dart';
import '../../product/db/schema/transaction.schema.dart';

/// Created by Balaji Malathi on 4/24/2025 at 20:13.
class TransactionView extends StatefulWidget {
  const TransactionView({super.key});

  @override
  State<TransactionView> createState() => _TransactionViewState();
}

class _TransactionViewState extends State<TransactionView> {
  void _openFilterSheet(TransactionViewModel model) {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 32,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFF79747E),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Row(
                children: [
                  const Text(
                    'Filter Transactions',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              FieldBuilder(
                label: "Category",
                child: DropdownButtonFormField<int>(
                  value: model.selectedCategory,
                  decoration: const InputDecoration(hintText: 'Category'),
                  items:
                      model.categoryList
                          .map(
                            (c) => DropdownMenuItem(
                              value: c.id,
                              child: Text("${c.icon} ${c.name}"),
                            ),
                          )
                          .toList(),
                  onChanged: (value) {
                    model.selectedCategory = value;
                  },
                ),
              ),
              FieldBuilder(
                label: "Transaction Type",
                child: DropdownButtonFormField<String>(
                  value: model.selectedType?.toCapitalize(),
                  decoration: const InputDecoration(
                    hintText: 'Transaction Type',
                  ),
                  items:
                      ['Credit', 'Debit']
                          .map(
                            (t) => DropdownMenuItem(value: t, child: Text(t)),
                          )
                          .toList(),
                  onChanged: (value) {
                    model.selectedType = value?.toLowerCase();
                  },
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Apply Filters'),
                  ),
                  TextButton(
                    onPressed: () {
                      model.selectedCategory = null;
                      model.selectedType = null;
                      Navigator.pop(context);
                    },
                    child: const Text('Clear Filters'),
                  ),
                ].divide(Spacing.vertical(8)),
              ),
            ].divide(Spacing.vertical(16)),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return BaseView<TransactionViewModel>(
      onModelReady: (TransactionViewModel model) {
        model.setContext(context);
        model.init();
        model.formInit(null);
      },
      builder:
          (context, model, child) => Scaffold(
            floatingActionButton: FloatingActionButton(
              onPressed: () {
                if(model.categoryList.isEmpty) {
                  toastification.show(
                    style: ToastificationStyle.simple,
                    title: const Text("❌ Please add categories to continue"),
                    autoCloseDuration: const Duration(seconds: 3),
                  );
                  return;
                }
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (BuildContext context) {
                      return TransactionForm();
                    },
                    fullscreenDialog: true,
                  ),
                );
              },
              child: Icon(Icons.add),
            ),
            body: Column(
              children: [
                Expanded(
                  child: StreamBuilder<List<Transaction>>(
                    stream: model.watchAllTransaction(),
                    builder: (context, snapshot) {
                      if (!snapshot.hasData) {
                        return Center(
                          child: CircularProgressIndicator.adaptive(),
                        );
                      }

                      final transactions = snapshot.data!;

                      if (transactions.isEmpty) {
                        return EmptyStateWidget(
                          asset: "assets/image/empty-document.png",
                          title: "No Transactions",
                          message: "Add new category to manage your budget",
                        );
                      }

                      final grouped = <String, List<Transaction>>{};

                      int count = 0;

                      // Step 1: Filter the list
                      final filtered = transactions.where((tx) {
                        final matchCategory = model.selectedCategory == null || tx.category.value?.id == model.selectedCategory;
                        final matchType = model.selectedType == null || tx.transactionType == model.selectedType;
                        return matchCategory && matchType;
                      }).toList();

                      // Step 2: Sort by createdAt (latest first)
                      filtered.sort((a, b) => b.createdAt.compareTo(a.createdAt));

                      for (var tx in filtered) {
                        if (model.selectedCategory != null &&
                            tx.category.value?.id != model.selectedCategory) {
                          continue;
                        }
                        if (model.selectedType != null &&
                            tx.transactionType !=
                                model.selectedType) {
                          continue;
                        }

                        final date = DateFormat.yMMMMd().format(
                          tx.createdAt,
                        );
                        grouped.putIfAbsent(date, () => []).add(tx);
                        count += 1;
                      }

                      final dateKeys = grouped.keys.toList();

                      if (dateKeys.isEmpty) {
                        return EmptyStateWidget(
                          asset: "assets/image/empty-document.png",
                          title: "No Transactions",
                          message: "Add new category to manage your budget",
                          action: TextButton(
                            onPressed: () {
                              model.selectedCategory = null;
                              model.selectedType = null;
                            },
                            child: const Text('Clear Filters'),
                          ),
                        );
                      }

                      return CustomScrollView(
                        slivers: [
                          SliverPersistentHeader(
                            pinned: true, // Makes it stick when scrolling
                            delegate: _StickyHeaderDelegate(
                              minHeight: 75,
                              maxHeight: 75,
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    model.state == ViewState.busy
                                        ? 'Transactions'
                                        : 'Transactions($count)',
                                    style: Theme.of(
                                      context,
                                    ).textTheme.headlineMedium?.copyWith(
                                      letterSpacing: -0.8,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ).pa(16),

                                  Stack(
                                    children: [
                                      IconButton(
                                        onPressed:
                                            () => _openFilterSheet(model),
                                        icon: Icon(SolarIconsBold.filter),
                                      ),

                                      AnimatedPositioned(
                                        top: model.filterEnabled ? -20.0 : 8.0,
                                        right:
                                            model.filterEnabled ? -20.0 : 8.0,
                                        duration: 300.ms,
                                        child: IgnorePointer(
                                          child: Icon(
                                            Icons.brightness_1,
                                            size: 16.0,
                                            color: Colors.redAccent,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),

                          for (final date in dateKeys)
                            SliverStickyHeader(
                              header: Container(
                                height: 36,
                                color: context.colors.surfaceDim,
                                alignment: Alignment.center,
                                child: Text(
                                  date,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              sliver: SliverList(
                                delegate: SliverChildBuilderDelegate((
                                  context,
                                  index,
                                ) {
                                  final tx = grouped[date]![index];
                                  return TransactionTile(transaction: tx);
                                }, childCount: grouped[date]!.length),
                              ),
                            ),
                          SliverPadding(
                            padding: EdgeInsets.only(
                              bottom: 80.0,
                            ), // Match FAB height + margin
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
    );
  }
}

// Delegate class for the sticky header
class _StickyHeaderDelegate extends SliverPersistentHeaderDelegate {
  final double minHeight;
  final double maxHeight;
  final Widget child;

  _StickyHeaderDelegate({
    required this.minHeight,
    required this.maxHeight,
    required this.child,
  });

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return Container(color: context.colors.surface, child: child);
  }

  @override
  double get maxExtent => maxHeight;

  @override
  double get minExtent => minHeight;

  @override
  bool shouldRebuild(_StickyHeaderDelegate oldDelegate) {
    return maxHeight != oldDelegate.maxHeight ||
        minHeight != oldDelegate.minHeight ||
        child != oldDelegate.child;
  }
}

class DateHeaderDelegate extends SliverPersistentHeaderDelegate {
  final String date;

  DateHeaderDelegate({required this.date});

  @override
  double get minExtent => 40;

  @override
  double get maxExtent => 40;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return Container(
      color: context.colors.surfaceDim,
      alignment: Alignment.center,
      child: Text(date, style: const TextStyle(fontWeight: FontWeight.bold)),
    );
  }

  @override
  bool shouldRebuild(covariant SliverPersistentHeaderDelegate oldDelegate) =>
      true;
}
