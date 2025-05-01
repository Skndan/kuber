import 'package:flutter/material.dart';
import 'package:isar/isar.dart';
import 'package:kuber/core/base/base_model.dart';
import 'package:kuber/core/enums/pref.dart';
import 'package:kuber/product/db/schema/user.schema.dart';
import 'package:toastification/toastification.dart';

import '../../product/db/db.dart';
import '../../product/db/schema/category.schema.dart';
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
    Navigator.of(context)
        .push(
          MaterialPageRoute<void>(
            builder: (BuildContext context) {
              return CategoryFormWidget(
                formKey: formKey,
                initialValue: data?.toJson(),
              );
            },
            fullscreenDialog: true,
          ),
        )
        .then((s) {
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

  Future<void> submit(Map? initialValue, Map<String, dynamic> form) async {
    try {
      // 1. Create category object
      final category =
          Category()
            ..color =
                form["color"] as int? ??
                0xFF000000 // Default color if null
            ..icon =
                form["icon"] as String? ??
                '📁' // Default icon
            ..name = form["name"] as String? ?? 'Unnamed'; // Default name

      // 2. Set ID if updating
      if (initialValue?["id"] != null) {
        category.id = initialValue?["id"] as int;
      }

      // 3. Perform transaction
      await db.isar.writeTxn(() async {
        // Load user once and set relationship
        final user = await db.user.get(uid);
        if (user != null) {
          category.user.value = user;
        }

        // Save category
        await db.category.put(category);

        // Save relationship
        if (user != null) {
          await category.user.save();
        }

        // Show appropriate toast
        toastification.show(
          context: context, // Ensure context is available
          style: ToastificationStyle.simple,
          title: Text(
            initialValue != null
                ? "✅ Category Updated"
                : "✅ New Category Added",
          ),
          autoCloseDuration: const Duration(seconds: 3),
        );
      });

      // 4. Navigate back if still mounted
      Navigator.of(context).pop();
    } catch (e) {
      // Error handling
      toastification.show(
        context: context,
        style: ToastificationStyle.simple,
        title: const Text("❌ Failed to save category"),
        autoCloseDuration: const Duration(seconds: 3),
      );
      debugPrint('Error saving category: $e');
    }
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
