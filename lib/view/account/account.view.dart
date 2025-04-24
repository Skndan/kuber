import 'package:flutter/material.dart';
import 'package:kuber/core/extensions/widget_extension.dart';

/// Created by Balaji Malathi on 4/23/2025 at 21:18.
class AccountView extends StatefulWidget {
  const AccountView({super.key});

  @override
  State<AccountView> createState() => _AccountViewState();
}

class _AccountViewState extends State<AccountView> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Accounts(1)',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              letterSpacing: -0.8,
              fontWeight: FontWeight.w600,
            ),
          ).pa(16),


          Card(
            child: Column(
              children: [
                Row(
                  children: [
                    Text("data"),
                  ],
                )
              ],
            ).pa(16),
          ).pa(12)
        ],
      ),
    );
  }
}
