import 'package:go_router/go_router.dart';
import 'package:kuber/app/router/routes.dart';
import 'package:flutter/material.dart';
import 'package:kuber/core/base/base_state.dart';
import 'package:kuber/core/extensions/widget_extension.dart';
import 'package:kuber/product/components/ui/empty_state.dart';
import 'package:kuber/product/components/ui/spacing.dart';
import 'package:kuber/features/account/presentation/account_viewmodel.dart';
import 'package:kuber/features/account/presentation/account_widget.dart';

import 'package:kuber/product/db/schema/account.schema.dart';

/// Created by Balaji Malathi on 4/23/2025 at 21:18.
class AccountView extends StatefulWidget {
  const AccountView({super.key});

  @override
  State<AccountView> createState() => _AccountViewState();
}

class _AccountViewState extends BaseState<AccountView, AccountViewModel> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton:
      FloatingActionButton(
        onPressed: () {
          context.push(Routes.accountForm, extra: null);
        },
        child: Icon(Icons.add),
      ),
      body: StreamBuilder<List<Account>>(
        stream: model.accounts,
        builder: (context, snapshot) {
          // check the snapshot (hasError, hasData, etc.)
          if (snapshot.hasError) {
            return Text("");
          } else if (snapshot.connectionState ==
              ConnectionState.waiting) {
            return Center(
              child: const CircularProgressIndicator.adaptive(),
            ); // adaptive make iOS or android circular progress accordingly
          }

          var data = snapshot.data;

          if (data == null) {
            return Center(
              child: EmptyStateWidget(
                asset: 'assets/image/empty-document.png',
                title: "No Accounts",
                message: "Add new accounts to manage your budget",
                action: ElevatedButton(
                  onPressed: () {
                    context.push(Routes.accountForm, extra: null);
                  },
                  child: Text("Add new"),
                ).pt(56),
              ),
            );
          }

          return data.isEmpty
              ? Center(
                child: EmptyStateWidget(
                  asset: 'assets/image/empty-document.png',
                  title: "No Accounts",
                  message: "Add new accounts to manage your budget",

                ),
              )
              : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Accounts(${data.length})',
                    style: Theme.of(
                      context,
                    ).textTheme.headlineMedium?.copyWith(
                      letterSpacing: -0.8,
                      fontWeight: FontWeight.w600,
                    ),
                  ).pa(16),
                  Expanded(
                    child: ListView.separated(
                      padding: EdgeInsets.fromLTRB(16, 0, 16, 82),
                      itemCount: data.length,
                      itemBuilder: (context, index) {
                        return AccountCard(
                          account: data[index],
                          onTap: () {
                            context.push(Routes.accountForm, extra: data[index]);
                          },
                        );
                      },
                      separatorBuilder: (
                        BuildContext context,
                        int index,
                      ) {
                        return Spacing.vertical(16);
                      },
                    ),
                  ),
                ],
              );
        },
      ),
    );
  }
}
