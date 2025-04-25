import 'package:drift/drift.dart';
import 'package:flutter/material.dart';
import 'package:kuber/core/base/base_model.dart';
import 'package:kuber/core/enums/pref.dart';
import 'package:kuber/product/db/db.dart';
import 'package:toastification/toastification.dart';

import 'view/account.form.dart' show AccountForm;

/// Created by Balaji Malathi on 4/24/2025 at 14:39.
class AccountViewModel extends BaseModel with BaseViewModel {
  @override
  void setContext(BuildContext context) => this.context = context;

  //region Variable Initialization

  String uid = '';
  bool _isEmpty = true;

  bool get isEmpty => _isEmpty;

  set isEmpty(bool value) {
    _isEmpty = value;
    notifyListeners();
  }

  //endregion
  @override
  void init() {
    uid = localManager.getString(Pref.uid);
  }

  Future submit(initialValue, form) async {
    if (initialValue?["id"] != null) {
      await db.accountsDao
          .updateAccount(
            AccountsCompanion(
              id: Value(initialValue["id"]),
              userId: Value(int.parse(uid)),
              type: Value(int.parse(form["type"])),
              name: Value(form["name"]),
              icon: Value(form["icon"]),
              accountNumber: Value(form["accountNumber"]),
              accountType: Value(form["accountType"]),
              updatedAt: Value(DateTime.now()),
              balance: Value(BigInt.parse(form["balance"])),
            ),
          )
          .then((s) {
            toastification.show(
              style: ToastificationStyle.simple,
              title: Text("✅ Account Updated"),
              autoCloseDuration: const Duration(seconds: 3),
              icon: null,
            );
          });
    } else {
      await db.accountsDao
          .insertAccount(
            AccountsCompanion(
              userId: Value(int.parse(uid)),
              type: Value(int.parse(form["type"])),
              name: Value(form["name"]),
              icon: Value(form["icon"]),
              accountNumber: Value(form["accountNumber"]),
              accountType: Value(form["accountType"]),
              balance: Value(BigInt.parse(form["balance"])),
            ),
          )
          .then((s) {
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
    var dd = await db.accountsDao.getAllAccount(int.parse(uid));
    _isEmpty = dd.isEmpty;
    setState(ViewState.idle);
  }

  Stream<List<Account>> getAccount() {
    return db.accountsDao.watchAllAccount(int.parse(uid));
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
