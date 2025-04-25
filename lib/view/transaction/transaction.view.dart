import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:kuber/core/base/base_view.dart';
import 'package:kuber/core/extensions/context_extension.dart';
import 'package:kuber/core/extensions/string_extension.dart';
import 'package:kuber/core/extensions/widget_extension.dart';
import 'package:kuber/product/components/ui/empty_state.dart';
import 'package:kuber/product/db/dao/transactions.dao.dart';
import 'package:kuber/product/db/db.dart';
import 'package:kuber/view/transaction/transaction.form.dart';
import 'package:kuber/view/transaction/transaction.tile.dart';
import 'package:kuber/view/transaction/transaction.viewmodel.dart';
import 'package:solar_icons/solar_icons.dart';

/// Created by Balaji Malathi on 4/24/2025 at 20:13.
class TransactionView extends StatefulWidget {
  const TransactionView({super.key});

  @override
  State<TransactionView> createState() => _TransactionViewState();
}

class _TransactionViewState extends State<TransactionView> {
  int? selectedCategory;
  String? selectedType;

  void _openFilterSheet() {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // DropdownButtonFormField<String>(
              //   value: selectedCategory,
              //   decoration: const InputDecoration(labelText: 'Category'),
              //   items:
              //       ['Food', 'Travel', 'Shopping']
              //           .map((c) => DropdownMenuItem(value: c, child: Text(c)))
              //           .toList(),
              //   onChanged: (value) {
              //     setState(() {
              //       selectedCategory = value;
              //     });
              //   },
              // ),
              // DropdownButtonFormField<String>(
              //   value: selectedType,
              //   decoration: const InputDecoration(
              //     labelText: 'Transaction Type',
              //   ),
              //   items:
              //       ['credit', 'debit']
              //           .map((t) => DropdownMenuItem(value: t, child: Text(t)))
              //           .toList(),
              //   onChanged: (value) {
              //     setState(() {
              //       selectedType = value;
              //     });
              //   },
              // ),
              // const SizedBox(height: 12),
              // ElevatedButton(
              //   onPressed: () => Navigator.pop(context),
              //   child: const Text('Apply Filters'),
              // ),
            ],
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
      },
      builder:
          (context, model, child) => Scaffold(
            floatingActionButton: FloatingActionButton(
              onPressed: () {
                // Navigator.push(context, MaterialPageRoute(builder: (context) => MultiCategoryTransactionForm()));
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
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Transactions(1)',
                      style: Theme.of(
                        context,
                      ).textTheme.headlineMedium?.copyWith(
                        letterSpacing: -0.8,
                        fontWeight: FontWeight.w600,
                      ),
                    ).pa(16),

                    IconButton(
                      onPressed: _openFilterSheet,
                      icon: Icon(SolarIconsBold.filter),
                    ),
                  ],
                ),
                Expanded(
                  child: StreamBuilder<List<TransactionWithDetails>>(
                    stream: db.transactionDao.watchAllTransactions(),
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
                          message: "No Transactions",
                        );
                      }

                      final grouped = <String, List<TransactionWithDetails>>{};

                      // for (final tx in transactions) {
                      //   final dateStr = DateFormat.yMMMMd().format(
                      //     tx.createdAt,
                      //   );
                      //   grouped.putIfAbsent(dateStr, () => []).add(tx);
                      // }

                      for (var tx in transactions) {
                        if (selectedCategory != null &&
                            tx.category?.id != selectedCategory) {
                          continue;
                        }
                        if (selectedType != null &&
                            tx.transaction.transactionType != selectedType) {
                          continue;
                        }

                        final date = DateFormat.yMMMMd().format(tx.transaction.createdAt);
                        grouped.putIfAbsent(date, () => []).add(tx);
                      }

                      final dateKeys = grouped.keys.toList();

                      return CustomScrollView(
                        slivers: [
                          for (final date in dateKeys) ...[
                            SliverPersistentHeader(
                              pinned: true,
                              delegate: DateHeaderDelegate(date: date),
                            ),
                            SliverList(
                              delegate: SliverChildBuilderDelegate((
                                context,
                                index,
                              ) {
                                final tx = grouped[date]![index];
                                return TransactionTile(transaction: tx);
                              }, childCount: grouped[date]!.length),
                            ),
                          ],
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
