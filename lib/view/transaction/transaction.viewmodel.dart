import 'package:drift/drift.dart';
import 'package:flutter/material.dart';
import 'package:kuber/core/base/base_model.dart';
import 'package:kuber/core/enums/enums.dart';
import 'package:kuber/product/db/db.dart';
import 'package:kuber/view/budget/budget.service.dart';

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

  List<CategoryData> _categoryList = [];

  List<CategoryData> get categoryList => _categoryList;

  set categoryList(List<CategoryData> value) {
    _categoryList = value;
    notifyListeners();
  }

  List<CategoryData> _selectedCategories = [];

  List<CategoryData> get selectedCategories => _selectedCategories;

  set selectedCategories(List<CategoryData> value) {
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

    CategoryData category = selectedCategories[_currentStep];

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

  Future formInit() async {
    setState(ViewState.busy);
    count = 0;
    categoryList = await db.categoryDao.getAllCategory(uid);
    accountList = await db.accountsDao.getAllAccount(uid);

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

  Future saveTransaction() async {
    for (var item in transactions) {
      TransactionsCompanion transaction = TransactionsCompanion(
        amount: Value(double.parse(item["amount"].toString())),
        userId: Value(uid),
        description: Value(item["description"]),
        account: Value(item["account"]),
        category: Value(item["category"]),
        paymentMode: Value(item["paymentMode"]),
        merchant: Value(item["merchant"]),
        createdAt: Value(item["createdAt"] ?? DateTime.now()),
        tagIds: Value(["daily"]),
      );

      var dd = await db.transactionDao.insertTransaction(transaction);

      await BudgetCalculationService(db).updateBudgetsAfterTransaction(dd);
    }
    Navigator.pop(context);
  }

  void setDefaultTransactions() {
    transactions.clear();

    for (var category in selectedCategories) {
      transactions.add({"category": category.id});
    }
  }
}
