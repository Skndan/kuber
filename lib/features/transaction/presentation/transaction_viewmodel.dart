import 'package:kuber/core/base/base_model.dart';
import 'package:kuber/core/command/command.dart';
import 'package:kuber/core/money/money.dart';
import 'package:kuber/product/db/schema/account.schema.dart';
import 'package:kuber/product/db/schema/category.schema.dart';
import 'package:kuber/product/db/schema/transaction.schema.dart';
import 'package:kuber/features/session/domain/session_repository.dart';
import 'package:kuber/features/account/domain/account_repository.dart';
import 'package:kuber/features/category/domain/category_repository.dart';
import 'package:kuber/features/transaction/domain/transaction_repository.dart';
import 'package:kuber/features/transaction/domain/transaction_draft.dart';
import 'package:kuber/features/transaction/domain/create_transactions_use_case.dart';
import 'package:kuber/features/transaction/domain/update_transaction_use_case.dart';
import 'package:kuber/product/analytics/analytics_service.dart';
import 'package:kuber/product/db/schema/transaction_kind.dart';

typedef TransferSave =
    ({
      Transaction? existing,
      Money amount,
      String fromId,
      String toId,
      DateTime date,
      String? note,
    });

class TransactionViewModel extends BaseModel {
  TransactionViewModel({
    required TransactionRepository transactions,
    required AccountRepository accounts,
    required CategoryRepository categories,
    required SessionRepository session,
    required CreateTransactionsUseCase createTransactions,
    required UpdateTransactionUseCase updateTransaction,
    AnalyticsService? analytics,
  }) : _transactions = transactions,
       _accounts = accounts,
       _categories = categories,
       _session = session,
       _createTransactions = createTransactions,
       _updateTransaction = updateTransaction,
       _analytics = analytics {
    initForm = bindCommand(Command1((tx) => guard(() => _initForm(tx))));
    save = bindCommand(Command1((tx) => guard(() => _save(tx))));
    saveTransfer = bindCommand(
      Command1((draft) => guard(() => _saveTransfer(draft))),
    );
  }

  final TransactionRepository _transactions;
  final AccountRepository _accounts;
  final CategoryRepository _categories;
  final SessionRepository _session;
  final CreateTransactionsUseCase _createTransactions;
  final UpdateTransactionUseCase _updateTransaction;
  final AnalyticsService? _analytics;

  late final Command1<void, Transaction?> initForm;

  /// Saves the form entries. Completes with the updated transaction on edit.
  late final Command1<Transaction?, Transaction?> save;

  late final Command1<void, TransferSave> saveTransfer;

  late final Stream<List<Transaction>> transactions = _transactions.watchAll(
    _session.userId,
  );

  String? _selectedCategory;
  String? get selectedCategory => _selectedCategory;
  set selectedCategory(String? value) {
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

  final List<Map<String, dynamic>> entries = [];

  String _accountError = '';
  String get accountError => _accountError;
  set accountError(String value) {
    _accountError = value;
    notifyListeners();
  }

  String? _accountId;
  String? get accountId => _accountId;
  set accountId(String? value) {
    _accountId = value;
    notifyListeners();
  }

  List<Account> accountList = [];
  List<Category> categoryList = [];
  final List<Category> selectedCategories = [];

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
    notifyListeners();
  }

  /// The form values stored for the category being filled in.
  Map<String, dynamic> get currentEntry {
    final id = selectedCategories[_currentStep].id;
    return entries.firstWhere((t) => t["category"] == id);
  }

  void storeCurrentEntry(Map<String, dynamic> form) {
    final id = selectedCategories[_currentStep].id;
    entries
      ..removeWhere((t) => t["category"] == id)
      ..add({...form, "category": id});
  }

  Future<void> _initForm(Transaction? transaction) async {
    if (transaction != null && transaction.category != null) {
      entries
        ..clear()
        ..add({
          "amount": '₹${transaction.amount.toInput}',
          "createdAt": transaction.createdAt,
          "account": transaction.account?.id,
          "category": transaction.category?.id,
          "merchant": transaction.merchant,
          "paymentMode": transaction.paymentMode,
          "description": transaction.description,
        });
      selectedCategories
        ..clear()
        ..add(transaction.category!);
      _step = 1;
      _currentStep = 0;
    }

    categoryList = await _categories.getAll(_session.userId);
    accountList = await _accounts.getAll(_session.userId);

    _accountId =
        transaction?.account?.id ?? _accountId ?? accountList.firstOrNull?.id;
  }

  void selectCategory(Category category) {
    if (!selectedCategories.remove(category)) {
      selectedCategories.add(category);
    }
    notifyListeners();
  }

  /// Moves the transaction being edited to [category], keeping [form].
  void changeCategory(Category category, Map<String, dynamic> form) {
    final entry = {...entries.single, ...form, 'category': category.id};
    entries
      ..clear()
      ..add(entry);
    selectedCategories
      ..clear()
      ..add(category);
    _step = 1;
    notifyListeners();
  }

  void setDefaultTransactions() {
    entries
      ..clear()
      ..addAll([
        for (final category in selectedCategories) {"category": category.id},
      ]);
  }

  Future<Transaction?> _save(Transaction? existing) async {
    final drafts =
        entries
            .where((entry) => entry['account'] != null)
            .map(TransactionDraft.fromForm)
            .toList();
    if (existing != null) {
      final draft = drafts.first;
      return _updateTransaction(
        existing.id,
        TransactionDraft(
          accountId: draft.accountId,
          categoryId: draft.categoryId,
          amount: draft.amount,
          createdAt: draft.createdAt,
          // Income or expense follows the category, which may have changed.
          kind: switch (existing.kind) {
            TransactionKind.refund || TransactionKind.transfer => existing.kind,
            _ => null,
          },
          toAccountId: existing.toAccount?.id,
          description: draft.description,
          merchant: draft.merchant,
          paymentMode: draft.paymentMode,
        ),
      );
    }
    await _createTransactions(drafts);
    await _trackNewExpenses(drafts);
    return null;
  }

  Future<void> _trackNewExpenses(List<TransactionDraft> drafts) async {
    final analytics = _analytics;
    if (analytics == null) return;
    final source = analytics.takeExpenseSource();
    for (final draft in drafts) {
      final category =
          categoryList.where((c) => c.id == draft.categoryId).firstOrNull;
      final kind =
          draft.kind ??
          switch (category?.type) {
            CategoryType.credit => TransactionKind.income,
            CategoryType.debt => TransactionKind.expense,
            _ => TransactionKind.expense,
          };
      if (kind != TransactionKind.expense) continue;
      await analytics.expenseAdded(source: source);
    }
  }

  Future<void> _saveTransfer(TransferSave draft) async {
    final transfer = TransactionDraft(
      kind: TransactionKind.transfer,
      accountId: draft.fromId,
      toAccountId: draft.toId,
      amount: draft.amount,
      createdAt: draft.date,
      description: draft.note,
    );
    if (draft.existing != null) {
      await _updateTransaction(draft.existing!.id, transfer);
    } else {
      await _createTransactions([transfer]);
    }
  }
}
