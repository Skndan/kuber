import 'package:flutter/material.dart';
import 'package:kuber/core/base/base_view.dart';
import 'package:kuber/core/extensions/widget_extension.dart';
import 'package:kuber/product/components/ui/empty_state.dart';
import 'package:kuber/product/components/ui/spacing.dart';
import 'package:kuber/view/account/account.viewmodel.dart';
import 'package:kuber/view/account/view/account.widget.dart';

import '../../../product/db/schema/account.schema.dart';

/// Created by Balaji Malathi on 4/23/2025 at 21:18.
class AccountView extends StatefulWidget {
  const AccountView({super.key});

  @override
  State<AccountView> createState() => _AccountViewState();
}

class _AccountViewState extends State<AccountView> {
  @override
  Widget build(BuildContext context) {
    return BaseView<AccountViewModel>(
      onModelReady: (AccountViewModel model) {
        model.setContext(context);
        model.init();
        model.getAccountList();
      },
      builder:
          (context, model, child) => Scaffold(
            floatingActionButton:
                !model.isEmpty
                    ? FloatingActionButton(
                      onPressed: () {
                        model.addAccount(null);
                      },
                      child: Icon(Icons.add),
                    )
                    : null,
            body: StreamBuilder<List<Account>>(
              stream: model.watchAllAccount(),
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
                          model.addAccount(null);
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
                        action: ElevatedButton(
                          onPressed: () {
                            model.addAccount(null);
                          },
                          child: Text("Add new"),
                        ).pt(56),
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
                                  model.addAccount(data[index]);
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
          ),
    );
  }
}
