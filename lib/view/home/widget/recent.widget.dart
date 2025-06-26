import 'package:flutter/material.dart';
import 'package:isar/isar.dart';
import 'package:kuber/core/cache/local_manager.dart';
import 'package:kuber/core/enums/pref.dart';
import 'package:kuber/core/extensions/widget_extension.dart';
import 'package:kuber/product/components/ui/empty_state.dart';
import 'package:kuber/product/db/db.dart';
import 'package:kuber/product/db/schema/transaction.schema.dart';
import 'package:kuber/product/db/schema/user.schema.dart';
import 'package:kuber/view/transaction/transaction.form.dart';
import 'package:kuber/view/transaction/transaction.tile.dart';

/// Created by Balaji Malathi on 6/26/2025 at 16:13.
class RecentTransaction extends StatefulWidget {
  const RecentTransaction({super.key});

  @override
  State<RecentTransaction> createState() => _RecentTransactionState();
}

class _RecentTransactionState extends State<RecentTransaction> {
  @override
  Widget build(BuildContext context) {
    int uid = LocalManager.instance.getInt(Pref.uid);
    return StreamBuilder(
      stream: db.transaction
          .filter()
          .user((q) => q.idEqualTo(uid))
          .sortByCreatedAtDesc() // requires an @Index() on createdAt
          .limit(5)
          .watch(fireImmediately: true),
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
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (BuildContext context) {
                        return TransactionForm();
                      },
                      fullscreenDialog: true,
                    ),
                  );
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
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (BuildContext context) {
                          return TransactionForm();
                        },
                        fullscreenDialog: true,
                      ),
                    );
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
