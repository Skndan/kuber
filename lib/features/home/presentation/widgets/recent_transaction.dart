import 'package:go_router/go_router.dart';
import 'package:kuber/app/router/routes.dart';
import 'package:flutter/material.dart';
import 'package:kuber/core/extensions/widget_extension.dart';
import 'package:kuber/product/components/ui/empty_state.dart';
import 'package:kuber/product/db/schema/transaction.schema.dart';
import 'package:kuber/features/transaction/presentation/widgets/transaction_tile.dart';

/// Created by Balaji Malathi on 6/26/2025 at 16:13.
class RecentTransaction extends StatelessWidget {
  const RecentTransaction({super.key, required this.transactions});

  final Stream<List<Transaction>> transactions;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Transaction>>(
      stream: transactions,
      builder: (context, snapshot) {
        // check the snapshot (hasError, hasData, etc.)
        if (snapshot.hasError) {
          return Text("");
        } else if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(
            child: const CircularProgressIndicator.adaptive(),
          ); // adaptive make iOS or android circular progress accordingly
        }

        var data = snapshot.data;

        if (data == null) {
          return Center(
            child: EmptyStateWidget(
              asset: 'assets/image/empty-document.png',
              title: "No transactions so far",
              message: "Add new transactions",
              action: ElevatedButton(
                onPressed: () {
                  context.push(Routes.transactionForm);
                },
                child: Text("Add new"),
              ).pt(24),
            ),
          );
        }
        return data.isEmpty
            ? Center(
              child: EmptyStateWidget(
                asset: 'assets/image/empty-document.png',
                title: "No transactions so far",
                message: "Add new transactions",
                action: ElevatedButton(
                  onPressed: () {
                    context.push(Routes.transactionForm);
                  },
                  child: Text("Add new"),
                ).pt(24),
              ),
            )
            : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [...data.map((e) => TransactionTile(transaction: e))],
            );
      },
    );
  }
}
