import 'package:flutter/material.dart';
import 'package:isar/isar.dart';
import 'package:kuber/core/base/base_model.dart';
import 'package:kuber/core/enums/pref.dart';
import 'package:kuber/product/db/schema/user.schema.dart';
import 'package:toastification/toastification.dart';

import '../../product/db/db.dart';
import '../../product/db/schema/category.schema.dart';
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

  void addCategory(Category? data) async {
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
    final category = Category()
      ..color = form["color"]
      ..icon = form["icon"]
      ..name = form["name"];

    category.user.value = await db.user.get(uid);

    if (initialValue?["id"] != null) {
      category.id = initialValue["id"];  // Set the ID for updating

      await db.category.put(category).then((s) {
        toastification.show(
          style: ToastificationStyle.simple,
          title: Text("✅ Category Updated"),
          autoCloseDuration: const Duration(seconds: 3),
          icon: null,
        );
      });
    } else {
      await db.category.put(category).then((s) {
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
    var dd = await db.category.where().findAll();
    _isEmpty = dd.isEmpty;
    setState(ViewState.idle);
  }

  Stream<List<Category>> getCategory() {
    Query<Category> usersWithA =
    db.category.filter().user((q) => q.idEqualTo(uid)).build();

    return usersWithA.watch(fireImmediately: true);

  }
}
