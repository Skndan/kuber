import 'package:flutter/material.dart';
import 'package:kuber/product/db/schema/account.schema.dart';

/// Shows [child] while [accounts] is empty.
class AccountCallout extends StatelessWidget {
  const AccountCallout({
    super.key,
    required this.accounts,
    required this.child,
  });

  final Stream<List<Account>> accounts;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Account>>(
      stream: accounts,
      builder: (context, snapshot) {
        if (snapshot.hasError) return const SizedBox();
        return (snapshot.data?.isEmpty ?? true) ? child : const SizedBox();
      },
    );
  }
}
