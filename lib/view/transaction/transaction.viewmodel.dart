import 'package:flutter/material.dart';
import 'package:isar/isar.dart';
import 'package:kuber/core/base/base_model.dart';
import 'package:kuber/core/enums/enums.dart';
import 'package:kuber/product/db/db.dart';
import 'package:kuber/product/db/schema/account.schema.dart';
import 'package:kuber/product/db/schema/transaction.schema.dart';
import 'package:kuber/product/db/schema/user.schema.dart';
import 'package:kuber/view/budget/budget.service.dart';

import '../../product/db/schema/category.schema.dart';

/// Created by Balaji Malathi on 4/24/2025 at 21:12.
class TransactionViewModel extends BaseModel with BaseViewModel {
  @override
  void setContext(BuildContext context) => this.context = context;

  //region Variable Initialization
  int uid = 0;

  int? _selectedCategory;

  int? get selectedCategory => _selectedCategory;

  set selectedCategory(int? value) {
    _selectedCategory = value;
    notifyListeners();
  }

  String? _selectedType;

  String? get selectedType => _selectedType;

  set selectedType(String? value) {
    _selectedType = value;
    notifyListeners();
  }

  bool get filterEnabled => (_selectedCategory ?? _selectedType) == null;

  int _count = 0;

  int get count => _count;

  set count(int value) {
    _count = value;
    notifyListeners();
  }

  Map<String, dynamic> _initialValue = {};

  Map<String, dynamic> get initialValue => _initialValue;

  set initialValue(Map<String, dynamic> value) {
    _initialValue = value;
    notifyListeners();
  }

  final List<Map<String, dynamic>> transactions = [];

  String _accountError = '';

  String get accountError => _accountError;

  set accountError(String value) {
    _accountError = value;
    notifyListeners();
  }

  int _accountId = 0;

  int get accountId => _accountId;

  set accountId(int value) {
    _accountId = value;
    notifyListeners();
  }

  List<Account> _accountList = [];

  List<Account> get accountList => _accountList;

  set accountList(List<Account> value) {
    _accountList = value;
    notifyListeners();
  }

  List<Category> _categoryList = [];

  List<Category> get categoryList => _categoryList;

  set categoryList(List<Category> value) {
    _categoryList = value;
    notifyListeners();
  }

  List<Category> _selectedCategories = [];

  List<Category> get selectedCategories => _selectedCategories;

  set selectedCategories(List<Category> value) {
    _selectedCategories = value;
    notifyListeners();
  }

  int _step = 0;

  int get step => _step;

  set step(int value) {
    _step = value;
    notifyListeners();
  }

  int _currentStep = 0;

  int get currentStep => _currentStep;

  set currentStep(int value) {
    _currentStep = value;

    Category category = selectedCategories[_currentStep];

    var transaction = transactions.firstWhere(
      (t) => t["category"] == category.id,
    );

    formKey.currentState?.patchValue({
      "amount": transaction["amount"],
      "account": transaction["account"],
      "createdAt": transaction["createdAt"],
      "category": transaction["category"],
      "merchant": transaction["merchant"],
      "paymentMode": transaction["paymentMode"],
    });

    notifyListeners();
  }

  //endregion

  @override
  void init() {
    uid = int.parse(localManager.getString(Pref.uid));
  }

  Stream<List<Transaction>> watchAllTransaction() {
    Query<Transaction> usersWithA =
        db.transaction.filter().user((q) => q.idEqualTo(uid)).build();

    return usersWithA.watch(fireImmediately: true);
  }

  Future formInit() async {
    setState(ViewState.busy);
    count = 0;

    categoryList =
        await db.category
            .filter()
            .user(
              (q) => q.idEqualTo(uid),
            ) // Assuming `id` is the field in `User`
            .findAll();

    accountList =
        await db.account
            .filter()
            .user(
              (q) => q.idEqualTo(uid),
            ) // Assuming `id` is the field in `User`
            .findAll();

    // Setting default when only one account is there
    if (accountList.length == 1) {
      accountId = 1;
    }

    setState(ViewState.idle);
  }

  Future selectCategory(category) async {
    if (selectedCategories.contains(category)) {
      selectedCategories.remove(category);
    } else {
      selectedCategories.add(category);
    }
    notifyListeners();
  }

  Future<void> saveTransaction() async {
    // try {

    var transactionId = 0;

      // Pre-load all necessary data in bulk
    final user = await db.user.get(uid);
    final accountIds = transactions.map((t) => t["account"] as int).toList();
    final categoryIds =
    transactions.map((t) => t["category"] as int).toList();

    final accounts = await db.account.getAll(accountIds);
    final categories = await db.category.getAll(categoryIds);
    await db.isar.writeTxn(() async {
      // Process all transactions in a single batch
      for (var item in transactions) {

        String cleaned = item["amount"].toString().replaceAll(RegExp(r'[^0-9.]'), '');
        print(cleaned);

        final txn =
            Transaction()
              ..amount = double.parse(cleaned)
              ..description = item["description"] as String?
              ..paymentMode = item["paymentMode"] as String?
              ..merchant = item["merchant"] as String?
              ..createdAt = _parseDateTime(item["createdAt"])
              ..tagIds = ["daily"]
              ..user.value = user
              ..account.value = accounts.firstWhere(
                (a) => a?.id == item["account"],
                orElse: () => null,
              )
              ..category.value = categories.firstWhere(
                (c) => c?.id == item["category"],
                orElse: () => null,
              );

        transactionId = await db.transaction.put(txn);
        await txn.user.save();
        await txn.account.save();
        await txn.category.save();
      }
    });

    await BudgetService.instance.updateBudgetsOnTransaction(transactionId);

    Navigator.pop(context);
    // } catch (e) {
    //   debugPrint('Error saving transactions: $e');
    //   // Show error feedback to user
    //   ScaffoldMessenger.of(context).showSnackBar(
    //     SnackBar(content: Text('Failed to save transactions: ${e.toString()}')),
    //   );
    // }
  }

  void setDefaultTransactions() {
    transactions.clear();

    for (var category in selectedCategories) {
      transactions.add({"category": category.id});
    }
  }

  DateTime _parseDateTime(dynamic date) {
    try {
      return date != null ? DateTime.parse(date.toString()) : DateTime.now();
    } catch (_) {
      return DateTime.now();
    }
  }
}
