import 'dart:async';

import 'package:kuber/core/base/base_model.dart';
import 'package:kuber/core/cache/local_manager.dart';
import 'package:kuber/core/command/command.dart';
import 'package:kuber/core/enums/pref.dart';
import 'package:kuber/core/money/money.dart';
import 'package:kuber/features/account/domain/account_repository.dart';
import 'package:kuber/features/budget/domain/budget_period.dart';
import 'package:kuber/features/budget/domain/budget_repository.dart';
import 'package:kuber/features/budget/domain/get_active_budgets_use_case.dart';
import 'package:kuber/features/home/domain/card_content.dart';
import 'package:kuber/features/home/domain/get_budget_summary_use_case.dart';
import 'package:kuber/features/home/domain/home_insights.dart';
import 'package:kuber/features/onboarding/domain/money_plan.dart';
import 'package:kuber/features/onboarding/domain/money_plan_repository.dart';
import 'package:kuber/features/onboarding/domain/onboarding_draft.dart';
import 'package:kuber/features/onboarding/domain/onboarding_draft_repository.dart';
import 'package:kuber/features/onboarding/domain/starter_categories.dart';
import 'package:kuber/features/profile/domain/settings_repository.dart';
import 'package:kuber/features/session/domain/session_repository.dart';
import 'package:kuber/features/session/domain/user_repository.dart';
import 'package:kuber/features/transaction/domain/transaction_repository.dart';
import 'package:kuber/product/db/schema/account.schema.dart';
import 'package:kuber/product/db/schema/budget.schema.dart';
import 'package:kuber/product/db/schema/transaction.schema.dart';
import 'package:kuber/product/db/schema/transaction_kind.dart';

const _periodOrder = ['monthly', 'weekly', 'daily', 'yearly'];

class HomeViewModel extends BaseModel {
  HomeViewModel({
    required AccountRepository accounts,
    required BudgetRepository budgets,
    required TransactionRepository transactions,
    required UserRepository users,
    required SessionRepository session,
    required GetBudgetSummaryUseCase getBudgetSummary,
    GetActiveBudgetsUseCase? activeBudgets,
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
       _activeBudgets = activeBudgets,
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
  final GetActiveBudgetsUseCase? _activeBudgets;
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
      .watchRecent(_session.userId, limit: 10);

  String? displayName;
  CardContent? cardContent;
  BudgetSummary? summary;
  List<LimitStatus> limits = [];
  MoneyPlan? plan;
  List<Account> accountList = [];
  List<Budget> budgetList = [];
  List<Transaction> transactionList = [];

  /// False until the first read, so home does not flash its empty state.
  bool transactionsLoaded = false;

  /// The period last asked for. [period] differs when it has no budget.
  String _period = 'monthly';

  /// The period [summary] is for.
  String period = 'monthly';

  /// Periods the user has a budget for.
  List<String> budgetPeriods = [];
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

  /// Transactions in the current month cycle.
  List<Transaction> get monthRows {
    final range = budgetPeriodRange(
      'monthly',
      DateTime.now(),
      monthStartDay: _monthStartDay,
    );
    return range == null
        ? transactionList
        : [
          for (final tx in transactionList)
            if (inPeriod(tx, range)) tx,
        ];
  }

  List<DaySpend> get week => lastSevenDays(transactionList, DateTime.now());

  List<MonthFlow> get months => lastSixMonths(
    transactionList,
    DateTime.now(),
    monthStartDay: _monthStartDay,
  );

  Money? get againstLastMonth => spendAgainstLastMonth(
    transactionList,
    DateTime.now(),
    monthStartDay: _monthStartDay,
  );

  int get _monthStartDay => _settings?.monthStartDay ?? 1;

  /// Categories in the area the user chose to spend less on.
  Set<String> get watchedCategories => switch (plan?.focusArea) {
    final area? => spendCategoriesIn(area),
    null => const {},
  };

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
          transactionsLoaded = true;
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
    return _fetch();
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

  Future<BudgetSummary?> _fetch() async {
    final request = ++_latest;
    final templates = await _budgets.getTemplates(_session.userId);
    final periods = [
      for (final p in _periodOrder)
        if (templates.any((b) => b.period == p)) p,
    ];
    final shown =
        periods.contains(_period) ? _period : periods.firstOrNull ?? _period;
    final result = await _getBudgetSummary(shown);
    final active = await _activeBudgets?.call(DateTime.now());
    if (request == _latest) {
      budgetPeriods = periods;
      period = shown;
      summary = result;
      limits = limitsToWatch(active ?? const []);
    }
    return result;
  }

  Future<void> _refresh() async {
    try {
      await _fetch();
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
