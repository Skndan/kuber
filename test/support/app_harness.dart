import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:kuber/app/router/app_router.dart';
import 'package:kuber/core/cache/local_manager.dart';
import 'package:kuber/core/notifier/theme_notifier.dart';
import 'package:kuber/features/account/data/drift_account_repository.dart';
import 'package:kuber/features/account/domain/account_repository.dart';
import 'package:kuber/features/budget/data/drift_budget_repository.dart';
import 'package:kuber/features/budget/domain/apply_month_cycle_use_case.dart';
import 'package:kuber/features/budget/domain/budget_repository.dart';
import 'package:kuber/features/budget/domain/ensure_budget_periods_use_case.dart';
import 'package:kuber/features/budget/domain/get_active_budgets_use_case.dart';
import 'package:kuber/features/budget/domain/save_budget_categories_use_case.dart';
import 'package:kuber/features/budget/domain/save_budget_use_case.dart';
import 'package:kuber/features/category/data/drift_category_repository.dart';
import 'package:kuber/features/category/domain/category_repository.dart';
import 'package:kuber/features/category/domain/save_category_use_case.dart';
import 'package:kuber/features/home/domain/get_budget_summary_use_case.dart';
import 'package:kuber/features/onboarding/data/consent_repository_impl.dart';
import 'package:kuber/features/onboarding/data/prefs_money_plan_repository.dart';
import 'package:kuber/features/onboarding/data/prefs_onboarding_draft_repository.dart';
import 'package:kuber/features/onboarding/domain/complete_onboarding_use_case.dart';
import 'package:kuber/features/onboarding/domain/consent_repository.dart';
import 'package:kuber/features/onboarding/domain/onboarding_draft_repository.dart';
import 'package:kuber/features/profile/domain/delete_local_data_use_case.dart';
import 'package:kuber/features/profile/domain/schedule_reminder_use_case.dart';
import 'package:kuber/features/profile/data/prefs_settings_repository.dart';
import 'package:kuber/features/profile/domain/purchases_repository.dart';
import 'package:kuber/features/profile/domain/settings_repository.dart';
import 'package:kuber/features/session/data/drift_user_repository.dart';
import 'package:kuber/features/session/data/prefs_session_repository.dart';
import 'package:kuber/features/session/domain/session_repository.dart';
import 'package:kuber/features/session/domain/start_session_use_case.dart';
import 'package:kuber/features/session/domain/unlock_app_use_case.dart';
import 'package:kuber/features/session/domain/user_repository.dart';
import 'package:kuber/features/transaction/data/drift_transaction_repository.dart';
import 'package:kuber/features/transaction/domain/create_transactions_use_case.dart';
import 'package:kuber/features/transaction/domain/delete_transaction_use_case.dart';
import 'package:kuber/features/transaction/domain/transaction_repository.dart';
import 'package:kuber/features/transaction/domain/update_transaction_use_case.dart';
import 'package:kuber/product/analytics/analytics_service.dart';
import 'package:kuber/product/db/app_database.dart';
import 'package:kuber/product/service/consent.service.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:toastification/toastification.dart';

import 'fake_lock.dart';
import 'test_database.dart';

/// First-open app: empty session, in-memory Drift, and lock off.
class AppHarness {
  AppHarness._(this.db, this.session, this.router, this.lock);

  static Future<AppHarness> create({FakeLock? lock}) async {
    SharedPreferences.setMockInitialValues({});
    await LocalManager.preferencesInit();
    await ConsentService.instance.init();
    final db = openTestDatabase();
    final session = PrefsSessionRepository(LocalManager.instance);
    final router = createRouter(isLoggedIn: () => session.isLoggedIn);
    return AppHarness._(
      db,
      session,
      router,
      lock ?? FakeLock(isEnabled: false),
    );
  }

  final AppDatabase db;
  final PrefsSessionRepository session;
  final GoRouter router;
  final FakeLock lock;

  late final users = DriftUserRepository(db);
  late final categories = DriftCategoryRepository(db);
  late final accounts = DriftAccountRepository(db);
  late final budgets = DriftBudgetRepository(db);
  late final transactions = DriftTransactionRepository(db);
  late final settings = PrefsSettingsRepository(LocalManager.instance);

  Widget get app {
    final ensurePeriods = EnsureBudgetPeriodsUseCase(
      budgets: budgets,
      settings: settings,
      runInTransaction: db.transaction,
    );
    final activeBudgets = GetActiveBudgetsUseCase(
      budgets: budgets,
      transactions: transactions,
      ensurePeriods: ensurePeriods,
      session: session,
    );
    return MultiProvider(
      providers: [
        Provider<AppDatabase>.value(value: db),
        Provider<ConsentService>.value(value: ConsentService.instance),
        Provider<ConsentRepository>.value(
          value: ConsentRepositoryImpl(ConsentService.instance),
        ),
        Provider<AnalyticsService>.value(value: AnalyticsService.silent()),
        Provider<PurchasesRepository>.value(value: _HarnessPurchases()),
        Provider<SessionRepository>.value(value: session),
        Provider<UserRepository>.value(value: users),
        Provider<CategoryRepository>.value(value: categories),
        Provider<AccountRepository>.value(value: accounts),
        Provider<BudgetRepository>.value(value: budgets),
        Provider<TransactionRepository>.value(value: transactions),
        Provider<SettingsRepository>.value(value: settings),
        Provider<OnboardingDraftRepository>.value(
          value: PrefsOnboardingDraftRepository(LocalManager.instance),
        ),
        Provider<ReminderScheduler>.value(value: _HarnessScheduler()),
        Provider<ScheduleReminderUseCase>.value(
          value: ScheduleReminderUseCase(
            settings: settings,
            users: users,
            session: session,
            scheduler: _HarnessScheduler(),
          ),
        ),
        Provider<DeleteLocalDataUseCase>.value(
          value: DeleteLocalDataUseCase(
            clearDatabase: db.clear,
            session: session,
          ),
        ),
        Provider<AppLock>.value(value: lock),
        Provider<UnlockAppUseCase>.value(value: UnlockAppUseCase(lock)),
        Provider<StartSessionUseCase>.value(
          value: StartSessionUseCase(
            users: users,
            session: session,
            deviceId: () async => 'test-device',
          ),
        ),
        Provider<CompleteOnboardingUseCase>.value(
          value: CompleteOnboardingUseCase(
            users: users,
            session: session,
            categories: categories,
            accounts: accounts,
            settings: settings,
            saveBudget: SaveBudgetUseCase(
              budgets: budgets,
              session: session,
              settings: settings,
              runInTransaction: db.transaction,
            ),
            createTransactions: CreateTransactionsUseCase(
              transactions: transactions,
              accounts: accounts,
              ensurePeriods: ensurePeriods,
              session: session,
              runInTransaction: db.transaction,
            ),
            drafts: PrefsOnboardingDraftRepository(LocalManager.instance),
            plans: PrefsMoneyPlanRepository(LocalManager.instance),
            runInTransaction: db.transaction,
          ),
        ),
        Provider<EnsureBudgetPeriodsUseCase>.value(value: ensurePeriods),
        Provider<GetActiveBudgetsUseCase>.value(value: activeBudgets),
        Provider<SaveBudgetUseCase>.value(
          value: SaveBudgetUseCase(
            budgets: budgets,
            session: session,
            settings: settings,
            runInTransaction: db.transaction,
          ),
        ),
        Provider<SaveBudgetCategoriesUseCase>.value(
          value: SaveBudgetCategoriesUseCase(
            budgets: budgets,
            session: session,
            runInTransaction: db.transaction,
          ),
        ),
        Provider<ApplyMonthCycleUseCase>.value(
          value: ApplyMonthCycleUseCase(
            settings: settings,
            budgets: budgets,
            session: session,
            runInTransaction: db.transaction,
          ),
        ),
        Provider<CreateTransactionsUseCase>.value(
          value: CreateTransactionsUseCase(
            transactions: transactions,
            accounts: accounts,
            ensurePeriods: ensurePeriods,
            session: session,
            runInTransaction: db.transaction,
          ),
        ),
        Provider<UpdateTransactionUseCase>.value(
          value: UpdateTransactionUseCase(
            transactions: transactions,
            accounts: accounts,
            ensurePeriods: ensurePeriods,
            runInTransaction: db.transaction,
          ),
        ),
        Provider<DeleteTransactionUseCase>.value(
          value: DeleteTransactionUseCase(
            transactions: transactions,
            accounts: accounts,
            runInTransaction: db.transaction,
          ),
        ),
        Provider<SaveCategoryUseCase>.value(
          value: SaveCategoryUseCase(
            categories: categories,
            transactions: transactions,
            accounts: accounts,
            session: session,
            runInTransaction: db.transaction,
          ),
        ),
        Provider<GetBudgetSummaryUseCase>.value(
          value: GetBudgetSummaryUseCase(
            activeBudgets: activeBudgets,
            transactions: transactions,
            session: session,
          ),
        ),
        ChangeNotifierProvider<ThemeNotifier>(
          create: (_) => ThemeNotifier(LocalManager.instance),
        ),
      ],
      child: ToastificationWrapper(
        child: Consumer<ThemeNotifier>(
          builder:
              (context, theme, _) => MaterialApp.router(
                routerConfig: router,
                theme: theme.currentTheme,
              ),
        ),
      ),
    );
  }
}

class _HarnessPurchases implements PurchasesRepository {
  @override
  Future<List<StorePackage>> currentPackages() async => const [];

  @override
  Future<bool> hasKuberPro() async => false;

  @override
  Future<PurchaseOutcome> purchase(String packageId) async =>
      PurchaseOutcome.cancelled;

  @override
  Future<void> restore() async {}

  @override
  void addCustomerInfoListener(void Function() listener) {}

  @override
  void removeCustomerInfoListener(void Function() listener) {}
}

class _HarnessScheduler implements ReminderScheduler {
  @override
  Future<bool> requestPermission() async => true;

  @override
  Future<bool> hasPermission() async => true;

  @override
  Future<void> scheduleDaily({
    required DateTime time,
    required String title,
    required String body,
    bool confirm = true,
  }) async {}

  @override
  Future<void> showNow({required String title, required String body}) async {}

  @override
  Future<void> cancel() async {}
}
