import 'package:kuber/features/budget/domain/apply_transaction_to_budgets_use_case.dart';
import 'package:go_router/go_router.dart';
import 'package:kuber/app/router/routes.dart';
import 'package:flutter/material.dart';
import 'package:isar/isar.dart';
import 'package:kuber/core/base/base_model.dart';
import 'package:kuber/core/command/command.dart';
import 'package:kuber/core/command/result.dart';
import 'package:kuber/core/enums/enums.dart';
import 'package:kuber/core/extensions/string_extension.dart';
import 'package:kuber/product/db/db.dart';
import 'package:kuber/product/db/schema/account.schema.dart';
import 'package:kuber/product/db/schema/transaction.schema.dart';
import 'package:kuber/product/db/schema/user.schema.dart';

import '../../product/db/schema/category.schema.dart';

/// Created by Balaji Malathi on 4/24/2025 at 21:12.
class TransactionViewModel extends BaseModel with BaseViewModel {
  TransactionViewModel({required this.applyToBudgets}) {
    initForm = bindCommand(Command1(_initForm));
  }

  late final Command1<void, Transaction?> initForm;
  final ApplyTransactionToBudgetsUseCase applyToBudgets;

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
      "description": transaction["description"],
    });

    notifyListeners();
  }

  //endregion

  @override
  void init() {
    uid = localManager.getInt(Pref.uid);
  }

  Stream<List<Transaction>> watchAllTransaction() {
    Query<Transaction> usersWithA =
        db.transaction.filter().user((q) => q.idEqualTo(uid)).build();

    return usersWithA.watch(fireImmediately: true);
  }

  Future<void> formInit(Transaction? transaction) async {
    await initForm.execute(transaction);
    if (transaction != null && initForm.completed) {
      formKey.currentState?.patchValue({
        "amount": transaction.amount.toString().toAmount,
        "createdAt": transaction.createdAt,
        "account": transaction.account.value?.id,
        "category": transaction.category.value?.id,
        "merchant": transaction.merchant,
        "paymentMode": transaction.paymentMode,
        "description": transaction.description,
      });
    }
  }

  Future<Result<void>> _initForm(Transaction? transaction) async {
    if (transaction != null) {
      // fill the form
      selectedCategories.clear();

      var tx = {
        "amount": transaction.amount.toAmount,
        "account": transaction.account.value?.id,
        "category": transaction.category.value?.id,
        "merchant": transaction.merchant,
        "paymentMode": transaction.paymentMode,
        "description": transaction.description,
      };

      transactions.add(tx);
      selectedCategories.add(transaction.category.value!);
      step = 1;
      currentStep = 0;
    }

    count = 0;

    categoryList =
        await db.category
            .filter()
            .user((q) => q.idEqualTo(uid))
            .sortByName()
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

    return const Result.ok(null);
  }

  Future selectCategory(category) async {
    if (selectedCategories.contains(category)) {
      selectedCategories.remove(category);
    } else {
      selectedCategories.add(category);
    }
    notifyListeners();
  }

  Future<void> saveTransaction(Transaction? transaction) async {
    var transactionId = 0;
    // try {

    if (transaction != null) {
      // Get old transaction
      var tx = await db.transaction.get(transaction.id);

      final accountIds = transactions.map((t) => t["account"] as int).toList();
      final accounts = await db.account.getAll(accountIds);

      // Update the transaction
      var item = transactions[0];

      String cleaned = item["amount"].toString().replaceAll(
        RegExp(r'[^0-9.]'),
        '',
      );

      debugPrint(item.toString());

      final txn =
          Transaction()
            ..id = transaction.id
            ..amount = double.parse(cleaned)
            ..description = item["description"] as String?
            ..paymentMode = item["paymentMode"] as String?
            ..merchant = item["merchant"] as String?
            ..createdAt = _parseDateTime(item["createdAt"])
            ..account.value = accounts.firstWhere(
              (a) => a?.id == item["account"],
              orElse: () => null,
            );

      await db.isar.writeTxn(() async {
        transactionId = await db.transaction.put(txn);
        await txn.user.save();
        await txn.account.save();
        await txn.category.save();
      });

      // Update the userbudget
      final oldCategory = tx!.category.value;
      if (oldCategory != null) {
        await applyToBudgets(
          userId: uid,
          categoryId: oldCategory.id,
          amount: txn.amount - tx.amount,
          date: txn.createdAt,
        );
      }

      // update the category budget
      tx = await db.transaction.get(transaction.id);
      // Navigate
      if (context.mounted && tx != null) {
        context.pushReplacement(Routes.transactionDetail, extra: tx);
      }

      return;
    }

    // Pre-load all necessary data in bulk
    final user = await db.user.get(uid);
    final accountIds = transactions.map((t) => t["account"] as int).toList();
    final categoryIds = transactions.map((t) => t["category"] as int).toList();

    final accounts = await db.account.getAll(accountIds);
    final categories = await db.category.getAll(categoryIds);

    await db.isar.writeTxn(() async {
      // Process all transactions in a single batch
      for (var item in transactions) {
        String cleaned = item["amount"].toString().replaceAll(
          RegExp(r'[^0-9.]'),
          '',
        );

        final txn =
            Transaction()
              ..amount = double.parse(cleaned)
              ..description = item["description"] as String?
              ..paymentMode = item["paymentMode"] as String?
              ..merchant = item["merchant"] as String?
              ..createdAt = _parseDateTime(item["createdAt"])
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

    await db.isar.writeTxn(() async {
      for (final item in transactions) {
        final account = accounts.firstWhere(
          (a) => a?.id == item["account"],
          orElse: () => null,
        );

        final category = categories.firstWhere(
          (a) => a?.id == item["category"],
          orElse: () => null,
        );

        String cleaned = item["amount"].toString().replaceAll(
          RegExp(r'[^0-9.]'),
          '',
        );

        if (account == null) continue;

        final amount = double.parse(cleaned);
        final type = category?.type; // item["transactionType"];

        switch (type) {
          case CategoryType.credit:
            account.balance = (account.balance ?? 0.0) + amount;
            break;
          case CategoryType.debit:
            account.balance = (account.balance ?? 0.0) - amount;
            break;
          case CategoryType.savings:
            account.balance = (account.balance ?? 0.0) - amount;
            break;
          case CategoryType.investment:
            account.balance = (account.balance ?? 0.0) - amount;
            break;
          case CategoryType.debt:
            account.balance = (account.balance ?? 0.0) - amount;
            break;
          case null:
            break;
        }

        await db.isar.accounts.put(account); // Save updated account

        // If you are also inserting transaction:
        final tx =
            Transaction()
              ..amount = amount
              ..account.value = account
              ..category.value = categories.firstWhere(
                (c) => c?.id == item["category"],
                orElse: () => null,
              );

        await db.isar.transactions.put(tx);
      }
    });

    final last = await db.transaction.get(transactionId);
    final lastCategory = last?.category.value;
    if (last != null && lastCategory != null) {
      await applyToBudgets(
        userId: uid,
        categoryId: lastCategory.id,
        amount: last.amount,
        date: last.createdAt,
      );
    }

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
