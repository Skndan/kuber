import 'dart:async';

import 'package:kuber/features/profile/domain/auth_repository.dart';
import 'package:kuber/core/base/base_model.dart';
import 'package:kuber/core/command/command.dart';
import 'package:kuber/product/db/schema/account.schema.dart';
import 'package:kuber/product/db/schema/budget.schema.dart';
import 'package:kuber/product/db/schema/transaction.schema.dart';
import 'package:kuber/features/session/domain/session_repository.dart';
import 'package:kuber/features/session/domain/user_repository.dart';
import 'package:kuber/features/account/domain/account_repository.dart';
import 'package:kuber/features/budget/domain/budget_repository.dart';
import 'package:kuber/features/transaction/domain/transaction_repository.dart';
import 'package:kuber/features/home/domain/card_content.dart';
import 'package:kuber/features/home/domain/get_budget_summary_use_case.dart';

class HomeViewModel extends BaseModel {
  HomeViewModel({
    required AuthRepository auth,
    required AccountRepository accounts,
    required BudgetRepository budgets,
    required TransactionRepository transactions,
    required UserRepository users,
    required SessionRepository session,
    required GetBudgetSummaryUseCase getBudgetSummary,
  }) : _auth = auth,
       _accounts = accounts,
       _budgets = budgets,
       _transactions = transactions,
       _users = users,
       _session = session,
       _getBudgetSummary = getBudgetSummary {
    loadSummary = bindCommand(
      Command1((period) => guard(() => _loadSummary(period))),
    );
  }

  final AuthRepository _auth;
  final AccountRepository _accounts;
  final BudgetRepository _budgets;
  final TransactionRepository _transactions;
  final UserRepository _users;
  final SessionRepository _session;
  final GetBudgetSummaryUseCase _getBudgetSummary;

  late final Command1<BudgetSummary?, String> loadSummary;

  late final Stream<AuthUser?> authUser = _auth.watchUser();
  late final Stream<List<Account>> accounts = _accounts.watchAll(
    _session.userId,
  );
  late final Stream<List<Budget>> budgetTemplates = _budgets.watchTemplates(
    _session.userId,
  );
  late final Stream<List<Transaction>> recentTransactions = _transactions
      .watchRecent(_session.userId);

  CardContent? cardContent;
  BudgetSummary? summary;

  String? _period;
  int _latest = 0;
  bool _disposed = false;
  final _watching = <StreamSubscription<Object?>>[];

  Future<BudgetSummary?> _loadSummary(String period) async {
    _period = period;
    if (_watching.isEmpty) {
      _watching.addAll([
        _transactions
            .watchRecent(_session.userId)
            .skip(1)
            .listen((_) => _refresh()),
        _budgets
            .watchTemplates(_session.userId)
            .skip(1)
            .listen((_) => _refresh()),
        _budgets
            .watchCategoryLimits(_session.userId)
            .skip(1)
            .listen((_) => _refresh()),
      ]);
    }
    cardContent ??= cardContentFor(
      (await _users.get(_session.userId))?.personaType ?? '',
    );
    return _fetch(period);
  }

  Future<BudgetSummary?> _fetch(String period) async {
    final request = ++_latest;
    final result = await _getBudgetSummary(period);
    if (request == _latest) summary = result;
    return result;
  }

  /// Reloads the summary after transactions, budgets, or category limits change.
  /// Runs beside [loadSummary], which would ignore a tap while busy.
  Future<void> _refresh() async {
    try {
      await _fetch(_period!);
    } on Exception {
      return;
    }
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    for (final subscription in _watching) {
      subscription.cancel();
    }
    super.dispose();
  }
}
