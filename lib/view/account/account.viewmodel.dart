import 'package:flutter/material.dart';
import 'package:isar/isar.dart';
import 'package:kuber/core/base/base_model.dart';
import 'package:kuber/core/enums/pref.dart';
import 'package:kuber/product/db/db.dart';
import 'package:kuber/product/db/schema/user.schema.dart';
import 'package:toastification/toastification.dart';

import '../../product/db/schema/account.schema.dart';
import 'view/account.form.dart' show AccountForm;

/// Created by Balaji Malathi on 4/24/2025 at 14:39.
class AccountViewModel extends BaseModel with BaseViewModel {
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
    uid = int.parse(localManager.getString(Pref.uid));
  }

  Future submit(initialValue, form) async {
    if (initialValue?["id"] != null) {
      // Update existing Account
      await db.account
          .put(
            Account()
              ..id = initialValue["id"]
              ..user.value = await db.user.get(
                uid,
              ) // Assuming you are linking user
              ..type = int.parse(form["type"])
              ..name = form["name"]
              ..icon = form["icon"]
              ..accountNumber = form["accountNumber"]
              ..accountType = form["accountType"]
              ..updatedAt = DateTime.now()
              ..balance = double.parse(form["balance"].toString()),
          )
          .then((_) {
            toastification.show(
              style: ToastificationStyle.simple,
              title: Text("✅ Account Updated"),
              autoCloseDuration: const Duration(seconds: 3),
              icon: null,
            );
          });
    } else {
      // Insert new Account
      await db.account
          .put(
            Account()
              ..user.value = await db.user.get(
                uid,
              ) // Assuming you are linking user
              ..type = int.parse(form["type"])
              ..name = form["name"]
              ..icon = form["icon"]
              ..accountNumber = form["accountNumber"]
              ..accountType = form["accountType"]
              ..balance = double.parse(form["balance"].toString()),
          )
          .then((_) {
            toastification.show(
              style: ToastificationStyle.simple,
              title: Text("✅ New Account Added"),
              autoCloseDuration: const Duration(seconds: 3),
              icon: null,
            );
          });
    }

    Navigator.of(context).pop();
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
