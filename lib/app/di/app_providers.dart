import 'package:kuber/features/widget/data/home_widget_plugin_publisher.dart';
import 'package:kuber/features/widget/data/prefs_widget_shortcut_repository.dart';
import 'package:kuber/features/widget/domain/home_widget_publisher.dart';
import 'package:kuber/features/widget/domain/sync_home_widget_use_case.dart';
import 'package:kuber/features/widget/domain/widget_shortcut_repository.dart';
import 'package:kuber/features/category/domain/save_category_use_case.dart';
import 'package:kuber/features/transaction/domain/delete_transaction_use_case.dart';
import 'package:kuber/features/budget/data/notification_budget_alert_notifier.dart';
import 'package:kuber/features/budget/data/prefs_budget_alert_log.dart';
import 'package:kuber/features/budget/domain/check_budget_alerts_use_case.dart';
import 'package:kuber/features/budget/domain/get_active_budgets_use_case.dart';
import 'package:kuber/features/budget/domain/ensure_budget_periods_use_case.dart';
import 'package:kuber/features/debug/data/notification_probe_service.dart';
import 'package:kuber/features/debug/domain/notification_probe.dart';
import 'package:kuber/features/profile/domain/delete_local_data_use_case.dart';
import 'package:kuber/features/profile/data/prefs_settings_repository.dart';
import 'package:kuber/features/profile/data/mailto_feedback_repository.dart';
import 'package:kuber/features/profile/data/revenuecat_purchases_repository.dart';
import 'package:kuber/features/profile/domain/feedback_repository.dart';
import 'package:kuber/features/profile/domain/purchases_repository.dart';
import 'package:kuber/features/profile/domain/settings_repository.dart';
import 'package:kuber/features/profile/data/notification_reminder_scheduler.dart';
import 'package:kuber/features/profile/domain/schedule_reminder_use_case.dart';
import 'package:kuber/features/home/domain/get_budget_summary_use_case.dart';
import 'package:kuber/features/transaction/domain/create_transactions_use_case.dart';
import 'package:kuber/features/transaction/domain/update_transaction_use_case.dart';
import 'package:kuber/features/budget/domain/save_budget_categories_use_case.dart';
import 'package:kuber/features/budget/domain/apply_month_cycle_use_case.dart';
import 'package:kuber/features/budget/domain/save_budget_use_case.dart';
import 'package:kuber/features/budget/data/drift_budget_repository.dart';
import 'package:kuber/features/budget/domain/budget_repository.dart';
import 'package:kuber/features/transaction/data/drift_transaction_repository.dart';
import 'package:kuber/features/transaction/domain/transaction_repository.dart';
import 'package:kuber/features/account/data/drift_account_repository.dart';
import 'package:kuber/features/account/domain/account_repository.dart';
import 'package:kuber/features/onboarding/data/prefs_money_plan_repository.dart';
import 'package:kuber/features/onboarding/data/prefs_onboarding_draft_repository.dart';
import 'package:kuber/features/onboarding/domain/complete_onboarding_use_case.dart';
import 'package:kuber/features/onboarding/domain/money_plan_repository.dart';
import 'package:kuber/features/onboarding/domain/onboarding_draft_repository.dart';
import 'package:kuber/features/session/domain/start_session_use_case.dart';
import 'package:kuber/features/category/data/drift_category_repository.dart';
import 'package:kuber/features/category/domain/category_repository.dart';
import 'package:kuber/features/onboarding/data/consent_repository_impl.dart';
import 'package:kuber/features/onboarding/domain/consent_repository.dart';
import 'package:kuber/features/session/data/drift_user_repository.dart';
import 'package:kuber/features/session/data/prefs_session_repository.dart';
import 'package:kuber/features/session/domain/session_repository.dart';
import 'package:kuber/features/session/domain/user_repository.dart';
import 'package:kuber/features/session/data/app_lock_service.dart';
import 'package:kuber/features/session/domain/unlock_app_use_case.dart';
import 'package:kuber/core/cache/local_manager.dart';
import 'package:kuber/core/notifier/theme_notifier.dart';
import 'package:kuber/product/db/app_database.dart';
import 'package:kuber/product/service/device.service.dart';
import 'package:kuber/product/service/notification.service.dart';
import 'package:kuber/product/analytics/analytics_service.dart';
import 'package:kuber/product/service/consent.service.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';

/// App-wide dependencies, ordered services, repositories, use cases, notifiers.
List<SingleChildWidget> appProviders({
  required LocalManager localManager,
  required AppDatabase database,
}) => [
  // Services
  Provider<LocalManager>.value(value: localManager),
  Provider<AppDatabase>.value(value: database),
  Provider<ConsentService>.value(value: ConsentService.instance),
  Provider<AnalyticsService>.value(
    value:
        AnalyticsService.isStarted
            ? AnalyticsService.instance
            : AnalyticsService.silent(),
  ),
  Provider<NotificationService>.value(value: NotificationService.instance),
  Provider<DeviceInfoService>.value(value: DeviceInfoService.instance),
  Provider<AppLock>(create: (c) => AppLockService(c.read())),
  Provider<ReminderScheduler>(
    create:
        (c) =>
            NotificationReminderScheduler(c.read(), c.read<ConsentService>()),
  ),
  Provider<NotificationProbe>(create: (_) => NotificationProbeService()),

  // Repositories
  Provider<SessionRepository>(create: (c) => PrefsSessionRepository(c.read())),
  Provider<UserRepository>(create: (c) => DriftUserRepository(c.read())),
  Provider<CategoryRepository>(
    create: (c) => DriftCategoryRepository(c.read()),
  ),
  Provider<ConsentRepository>(
    create: (c) => ConsentRepositoryImpl(c.read<ConsentService>()),
  ),
  Provider<AccountRepository>(create: (c) => DriftAccountRepository(c.read())),
  Provider<BudgetRepository>(create: (c) => DriftBudgetRepository(c.read())),
  Provider<TransactionRepository>(
    create: (c) => DriftTransactionRepository(c.read()),
  ),
  Provider<FeedbackRepository>(create: (_) => MailtoFeedbackRepository()),
  Provider<PurchasesRepository>(create: (_) => RevenueCatPurchasesRepository()),
  Provider<SettingsRepository>(
    create: (c) => PrefsSettingsRepository(c.read()),
  ),
  Provider<WidgetShortcutRepository>(
    create: (c) => PrefsWidgetShortcutRepository(c.read()),
  ),
  Provider<HomeWidgetPublisher>(create: (_) => HomeWidgetPluginPublisher()),

  // Use cases
  Provider<StartSessionUseCase>(
    create: (c) {
      final device = c.read<DeviceInfoService>();
      return StartSessionUseCase(
        users: c.read(),
        session: c.read(),
        deviceId: () async => (await device.getDeviceInfo()).deviceId,
      );
    },
  ),
  Provider<UnlockAppUseCase>(create: (c) => UnlockAppUseCase(c.read())),
  Provider<OnboardingDraftRepository>(
    create: (c) => PrefsOnboardingDraftRepository(c.read()),
  ),
  Provider<MoneyPlanRepository>(
    create: (c) => PrefsMoneyPlanRepository(c.read()),
  ),
  Provider<SaveBudgetUseCase>(
    create:
        (c) => SaveBudgetUseCase(
          budgets: c.read(),
          session: c.read(),
          settings: c.read(),
          runInTransaction: database.transaction,
        ),
  ),
  Provider<EnsureBudgetPeriodsUseCase>(
    create:
        (c) => EnsureBudgetPeriodsUseCase(
          budgets: c.read(),
          settings: c.read(),
          runInTransaction: database.transaction,
        ),
  ),
  Provider<GetActiveBudgetsUseCase>(
    create:
        (c) => GetActiveBudgetsUseCase(
          budgets: c.read(),
          transactions: c.read(),
          ensurePeriods: c.read(),
          session: c.read(),
        ),
  ),
  Provider<CheckBudgetAlertsUseCase>(
    create:
        (c) => CheckBudgetAlertsUseCase(
          settings: c.read(),
          activeBudgets: c.read(),
          alerts: NotificationBudgetAlertNotifier(c.read()),
          log: PrefsBudgetAlertLog(c.read()),
        ),
  ),
  Provider<ApplyMonthCycleUseCase>(
    create:
        (c) => ApplyMonthCycleUseCase(
          settings: c.read(),
          budgets: c.read(),
          session: c.read(),
          runInTransaction: database.transaction,
        ),
  ),
  Provider<SaveBudgetCategoriesUseCase>(
    create:
        (c) => SaveBudgetCategoriesUseCase(
          budgets: c.read(),
          session: c.read(),
          runInTransaction: database.transaction,
        ),
  ),
  Provider<CreateTransactionsUseCase>(
    create:
        (c) => CreateTransactionsUseCase(
          transactions: c.read(),
          accounts: c.read(),
          ensurePeriods: c.read(),
          session: c.read(),
          runInTransaction: database.transaction,
          checkBudgetAlerts: c.read(),
        ),
  ),
  Provider<CompleteOnboardingUseCase>(
    create:
        (c) => CompleteOnboardingUseCase(
          users: c.read(),
          session: c.read(),
          categories: c.read(),
          accounts: c.read(),
          settings: c.read(),
          saveBudget: c.read(),
          createTransactions: c.read(),
          drafts: c.read(),
          plans: c.read(),
          runInTransaction: database.transaction,
        ),
  ),
  Provider<UpdateTransactionUseCase>(
    create:
        (c) => UpdateTransactionUseCase(
          transactions: c.read(),
          accounts: c.read(),
          ensurePeriods: c.read(),
          runInTransaction: database.transaction,
          checkBudgetAlerts: c.read(),
        ),
  ),
  Provider<DeleteTransactionUseCase>(
    create:
        (c) => DeleteTransactionUseCase(
          transactions: c.read(),
          accounts: c.read(),
          runInTransaction: database.transaction,
          checkBudgetAlerts: c.read(),
        ),
  ),
  Provider<SaveCategoryUseCase>(
    create:
        (c) => SaveCategoryUseCase(
          categories: c.read(),
          transactions: c.read(),
          accounts: c.read(),
          session: c.read(),
          runInTransaction: database.transaction,
        ),
  ),
  Provider<GetBudgetSummaryUseCase>(
    create:
        (c) => GetBudgetSummaryUseCase(
          activeBudgets: c.read(),
          transactions: c.read(),
          session: c.read(),
        ),
  ),
  Provider<ScheduleReminderUseCase>(
    create:
        (c) => ScheduleReminderUseCase(
          settings: c.read(),
          users: c.read(),
          session: c.read(),
          scheduler: c.read(),
        ),
  ),
  Provider<SyncHomeWidgetUseCase>(
    create:
        (c) => SyncHomeWidgetUseCase(
          shortcuts: c.read(),
          categories: c.read(),
          session: c.read(),
          publisher: c.read(),
        ),
  ),
  Provider<DeleteLocalDataUseCase>(
    create:
        (c) => DeleteLocalDataUseCase(
          clearDatabase: database.clear,
          session: c.read(),
          clearOnboarding: () async {
            final plans = c.read<MoneyPlanRepository>();
            final drafts = c.read<OnboardingDraftRepository>();
            await plans.clear();
            await drafts.clear();
          },
          clearWidget: () async {
            final shortcuts = c.read<WidgetShortcutRepository>();
            final sync = c.read<SyncHomeWidgetUseCase>();
            await shortcuts.clear();
            await sync();
          },
        ),
  ),

  // Notifiers
  ChangeNotifierProvider<ThemeNotifier>(
    create: (_) => ThemeNotifier(localManager),
  ),
];
