import 'package:flutter/material.dart';
import 'package:isar/isar.dart';
import 'package:kuber/core/cache/local_manager.dart';
import 'package:kuber/core/enums/pref.dart';
import 'package:kuber/product/components/ui/callout.dart';
import 'package:kuber/product/db/db.dart';
import 'package:kuber/product/db/schema/account.schema.dart';
import 'package:kuber/product/db/schema/budget.schema.dart';
import 'package:kuber/product/db/schema/user.schema.dart';

/// Created by Balaji Malathi on 6/17/2025 at 11:43.
class BudgetCallout extends StatefulWidget {
  final CalloutBox child;

  const BudgetCallout({super.key, required this.child});

  @override
  State<BudgetCallout> createState() => _BudgetCalloutState();
}

class _BudgetCalloutState extends State<BudgetCallout> {
  @override
  Widget build(BuildContext context) {
    int uid = LocalManager.instance.getInt(Pref.uid);
    return StreamBuilder(
      stream:
          db.budget
              .filter()
              .user(
                (q) => q.idEqualTo(uid),
              ) // Assuming `id` is the field in `User`
              .watch(fireImmediately: true),
      builder: (context, snapshot) {
        if (snapshot.hasError) return SizedBox();

        return snapshot.hasData
            ? snapshot.data!.isEmpty
                ? widget.child
                : SizedBox()
            : widget.child;
      },
    );
  }
}
