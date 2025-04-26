import 'package:drift/drift.dart';
import 'package:flutter/material.dart';
import 'package:kuber/core/base/base_model.dart';
import 'package:kuber/core/enums/pref.dart';
import 'package:toastification/toastification.dart';

import '../../product/db/db.dart';
import 'category.model.dart';
import 'category.widget.dart';

/// Created by Balaji Malathi on 4/23/2025 at 15:05.
class CategoryViewModel extends BaseModel with BaseViewModel {
  @override
  void setContext(BuildContext context) => this.context = context;

  //region Variable Initialization

  // List<CategoryModel> data = [
  //   CategoryModel(id: 1, color: 4294913811, icon: '2', name: 'Groceries'),
  // ];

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

  void addCategory(CategoryData? data) async {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext context) {
          return CategoryFormWidget(
            formKey: formKey,
            initialValue: data?.toJson(),
          );
        },
        fullscreenDialog: true,
      ),
    ).then((s){
      getCategoryList();
    });
    // showModalBottomSheet(
    //   context: context,
    //   isScrollControlled: true,
    //   builder: (context) {
    //     return CategoryFormWidget(formKey: formKey, initialValue: data?.toJson());
    //   },
    // ).then((value) {});
  }

  Future submit(initialValue, form) async {
    if (initialValue?["id"] != null) {
      await db.categoryDao
          .updateCategory(
            CategoryCompanion(
              id: Value(initialValue["id"]),
              color: Value(form["color"]),
              icon: Value(form["icon"]),
              name: Value(form["name"]),
              userId: Value(int.parse(uid)),
            ),
          )
          .then((s) {
            toastification.show(
              style: ToastificationStyle.simple,
              title: Text("✅ Category Updated"),
              autoCloseDuration: const Duration(seconds: 3),
              icon: null,
            );
          });
    } else {
      await db.categoryDao
          .insertCategory(
            CategoryCompanion(
              color: Value(form["color"]),
              icon: Value(form["icon"]),
              name: Value(form["name"]),
              userId: Value(int.parse(uid)),
            ),
          )
          .then((s) {
            toastification.show(
              style: ToastificationStyle.simple,
              title: Text("✅ New Category Added"),
              autoCloseDuration: const Duration(seconds: 3),
              icon: null,
            );
          });
    }

    Navigator.of(context).pop();
  }

  Future getCategoryList() async {
    setState(ViewState.busy);
    var dd = await db.categoryDao.getAllCategory(int.parse(uid));
    _isEmpty = dd.isEmpty;
    setState(ViewState.idle);
  }

  Stream<List<CategoryData>> getCategory() {
    return db.categoryDao.watchAllCategory(int.parse(uid));
  }
}
