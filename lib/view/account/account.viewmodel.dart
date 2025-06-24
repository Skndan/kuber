import 'package:flutter/material.dart';
import 'package:isar/isar.dart';
import 'package:kuber/core/base/base_model.dart';
import 'package:kuber/core/cache/local_manager.dart';
import 'package:kuber/core/enums/pref.dart';
import 'package:kuber/product/db/db.dart';
import 'package:kuber/product/db/schema/user.schema.dart';
import 'package:toastification/toastification.dart';

import '../../product/db/schema/account.schema.dart';
import 'view/account.form.dart' show AccountForm;

/// Created by Balaji Malathi on 4/24/2025 at 14:39.
class AccountViewModel extends BaseModel with BaseViewModel, SupabaseSync {
  @override
  void setContext(BuildContext context) => this.context = context;

  //region Variable Initialization

  int uid = 0;
  bool _isEmpty = true;

  bool get isEmpty => _isEmpty;

  set isEmpty(bool value) {
    _isEmpty = value;
    notifyListeners();
  }

  //endregion
  @override
  void init() {
    uid = localManager.getInt(Pref.uid);
  }

  Future<void> submit(Map? initialValue, Map<String, dynamic> form) async {
    try {
      final accountType =
          AccountType()
            ..id = int.tryParse(form["type"].toString()) ?? 0
            ..name = form["accountType"]?.toString() ?? ''
            ..icon = form["icon"]?.toString() ?? '';

      final account =
          Account()
            ..name = form["name"]?.toString() ?? ''
            ..accountNumber = form["accountNumber"]?.toString()
            ..balance = double.tryParse(form["balance"].toString()) ?? 0.0
            ..accountType = accountType;

      // Set common fields
      if (initialValue?["id"] != null) {
        account
          ..id = initialValue?["id"]
          ..updatedAt = DateTime.now();
      }

      await db.isar.writeTxn(() async {
        // Load user once and reuse
        final user = await db.user.get(uid);
        account.user.value = user;

        await db.account.put(account);

        sync("account", account);

        await account.user.save(); // Save relationship
      });

      toastification.show(
        style: ToastificationStyle.simple,
        title: Text(
          initialValue != null ? "✅ Account Updated" : "✅ New Account Added",
        ),
        autoCloseDuration: const Duration(seconds: 3),
      );

      Navigator.of(context).pop();
    } catch (e) {
      toastification.show(
        style: ToastificationStyle.simple,
        title: const Text("❌ Failed to save account"),
        autoCloseDuration: const Duration(seconds: 3),
      );
      debugPrint('Error saving account: $e');
    }
  }

  Future getAccountList() async {
    setState(ViewState.busy);

    var accountList =
        await db.account
            .filter()
            .user(
              (q) => q.idEqualTo(uid),
            ) // Assuming `id` is the field in `User`
            .findAll();

    _isEmpty = accountList.isEmpty;
    setState(ViewState.idle);
  }

  Stream<List<Account>> watchAllAccount() {
    Query<Account> usersWithA =
        db.account.filter().user((q) => q.idEqualTo(uid)).build();

    return usersWithA.watch(fireImmediately: true);
  }

  void addAccount(account) {
    Navigator.of(context)
        .push(
          MaterialPageRoute<void>(
            builder: (BuildContext context) {
              return AccountForm(account: account);
            },
            fullscreenDialog: true,
          ),
        )
        .then((value) async {
          await getAccountList();
        });
  }
}

mixin class SupabaseSync {

  bool isSyncEnabled = LocalManager.instance.getBool(Pref.sync);

  sync(String tableName, dynamic table) {
    if (!isSyncEnabled) {
      return;
    }

    switch(tableName) {
      case "account":

    }
  }


}
