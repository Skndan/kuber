import 'dart:async';

import 'package:kuber/core/base/base_model.dart';
import 'package:kuber/core/cache/local_manager.dart';
import 'package:kuber/core/command/command.dart';
import 'package:kuber/core/enums/pref.dart';
import 'package:kuber/core/money/money.dart';
import 'package:kuber/features/account/domain/account_repository.dart';
import 'package:kuber/features/budget/domain/budget_period.dart';
import 'package:kuber/features/budget/domain/budget_repository.dart';
import 'package:kuber/features/budget/domain/budget_spending.dart';
import 'package:kuber/features/home/domain/card_content.dart';
import 'package:kuber/features/home/domain/get_budget_summary_use_case.dart';
import 'package:kuber/features/onboarding/domain/money_plan.dart';
import 'package:kuber/features/onboarding/domain/money_plan_repository.dart';
import 'package:kuber/features/onboarding/domain/onboarding_draft.dart';
import 'package:kuber/features/onboarding/domain/onboarding_draft_repository.dart';
import 'package:kuber/features/profile/domain/settings_repository.dart';
import 'package:kuber/features/session/domain/session_repository.dart';
import 'package:kuber/features/session/domain/user_repository.dart';
import 'package:kuber/features/transaction/domain/transaction_repository.dart';
import 'package:kuber/product/db/schema/account.schema.dart';
import 'package:kuber/product/db/schema/budget.schema.dart';
import 'package:kuber/product/db/schema/category.schema.dart';
import 'package:kuber/product/db/schema/transaction.schema.dart';
import 'package:kuber/product/db/schema/transaction_kind.dart';

class HomeViewModel extends BaseModel {
  HomeViewModel({
    required AccountRepository accounts,
    required BudgetRepository budgets,
    required TransactionRepository transactions,
    required UserRepository users,
    required SessionRepository session,
    required GetBudgetSummaryUseCase getBudgetSummary,
    MoneyPlanRepository? plans,
    OnboardingDraftRepository? drafts,
    SettingsRepository? settings,
    LocalManager? prefs,
  }) : _accounts = accounts,
       _budgets = budgets,
       _transactions = transactions,
       _users = users,
       _session = session,
       _getBudgetSummary = getBudgetSummary,
       _plans = plans,
       _drafts = drafts,
       _settings = settings,
       _prefs = prefs ?? LocalManager.instance {
    loadSummary = bindCommand(
      Command1((period) => guard(() => _loadSummary(period))),
    );
  }

  final AccountRepository _accounts;
  final BudgetRepository _budgets;
  final TransactionRepository _transactions;
  final UserRepository _users;
  final SessionRepository _session;
  final GetBudgetSummaryUseCase _getBudgetSummary;
  final MoneyPlanRepository? _plans;
  final OnboardingDraftRepository? _drafts;
  final SettingsRepository? _settings;
  final LocalManager _prefs;

  late final Command1<BudgetSummary?, String> loadSummary;

  late final Stream<List<Account>> accounts = _accounts.watchAll(
    _session.userId,
  );
  late final Stream<List<Budget>> budgetTemplates = _budgets.watchTemplates(
    _session.userId,
  );
  late final Stream<List<Transaction>> recentTransactions = _transactions
      .watchRecent(_session.userId);

  String? displayName;
  CardContent? cardContent;
  BudgetSummary? summary;
  MoneyPlan? plan;
  List<Account> accountList = [];
  List<Budget> budgetList = [];
  List<Transaction> transactionList = [];

  String? _period;
  int _latest = 0;
  bool _disposed = false;
  final _watching = <StreamSubscription<Object?>>[];

  bool get checklistDismissed => _prefs.getBool(Pref.setupChecklistDismissed);

  bool get reminderOn => _settings?.reminderEnabled ?? false;

  List<String> get missingChecklist => [
    if (_plans != null && plan == null) 'Build my plan',
    if (accountList.isEmpty) 'Add an account',
    if (budgetList.isEmpty) 'Set a budget',
    if (!transactionList.any((tx) => tx.kind == TransactionKind.expense))
      'Log an expense',
    if (!reminderOn) 'Turn on a reminder',
  ];

  bool get showChecklist => !checklistDismissed && missingChecklist.isNotEmpty;

  List<({Category category, Money amount})> get breakdown {
    final startDay = _settings?.monthStartDay ?? 1;
    final range = budgetPeriodRange(
      'monthly',
      DateTime.now(),
      monthStartDay: startDay,
    );
    final rows =
        range == null
            ? transactionList
            : transactionList.where((tx) {
              return !tx.createdAt.isBefore(startOfDay(range.start)) &&
                  tx.createdAt.isBefore(nextDay(range.end));
            });
    return spendByCategory(rows);
  }

  Money get loggedOnFocus {
    final focus = plan?.focusArea;
    if (focus == null) return Money.zero;
    return breakdown
        .where((row) => row.category.name == focus)
        .fold(Money.zero, (sum, row) => sum + row.amount);
  }

  DateTime? get lastExpenseAt {
    final expenses =
        transactionList
            .where((tx) => tx.kind == TransactionKind.expense)
            .toList()
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return expenses.firstOrNull?.createdAt;
  }

  String get missedSince {
    final last = lastExpenseAt;
    if (last == null) return '';
    const names = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];
    return names[last.weekday - 1];
  }

  bool get showMissedDays {
    final today = _dayKey(DateTime.now());
    if (_prefs.getString(Pref.missedDaysHiddenOn) == today) return false;
    if (_prefs.getString(Pref.spentNothingOn) == today) return false;
    final last = lastExpenseAt;
    if (last == null) return false;
    return startOfDay(DateTime.now()).difference(startOfDay(last)).inDays >= 2;
  }

  Future<BudgetSummary?> _loadSummary(String period) async {
    _period = period;
    plan = _plans?.load();
    if (_watching.isEmpty) {
      _watching.addAll([
        _transactions.watchAll(_session.userId).listen((rows) {
          transactionList = rows;
          notifyListeners();
        }),
        _accounts.watchAll(_session.userId).listen((rows) {
          accountList = rows;
          notifyListeners();
        }),
        _budgets.watchTemplates(_session.userId).listen((rows) {
          budgetList = rows;
          notifyListeners();
        }),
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
    final user = await _users.get(_session.userId);
    displayName = user?.name;
    cardContent ??= cardContentFor(user?.personaType ?? '');
    return _fetch(period);
  }

  Future<void> dismissChecklist() async {
    await _prefs.setBool(Pref.setupChecklistDismissed, true);
    notifyListeners();
  }

  Future<void> hideMissedDays() async {
    await _prefs.setString(Pref.missedDaysHiddenOn, _dayKey(DateTime.now()));
    notifyListeners();
  }

  Future<void> markSpentNothing() async {
    await _prefs.setString(Pref.spentNothingOn, _dayKey(DateTime.now()));
    notifyListeners();
  }

  Future<void> startPlanQuiz() async {
    final draft =
        OnboardingDraft()
          ..quizOnly = true
          ..step = OnboardingStep.persona;
    await _drafts?.save(draft);
  }

  String _dayKey(DateTime day) =>
      '${day.year}-${day.month.toString().padLeft(2, '0')}-${day.day.toString().padLeft(2, '0')}';

  Future<BudgetSummary?> _fetch(String period) async {
    final request = ++_latest;
    final result = await _getBudgetSummary(period);
    if (request == _latest) summary = result;
    return result;
  }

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
