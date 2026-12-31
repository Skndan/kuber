import 'package:kuber/features/category/domain/save_category_use_case.dart';
import 'package:kuber/features/transaction/domain/delete_transaction_use_case.dart';
import 'package:kuber/features/budget/domain/get_active_budgets_use_case.dart';
import 'package:kuber/features/budget/domain/ensure_budget_periods_use_case.dart';
import 'package:kuber/features/debug/data/notification_probe_service.dart';
import 'package:kuber/features/debug/domain/notification_probe.dart';
import 'package:kuber/features/profile/domain/delete_local_data_use_case.dart';
import 'package:kuber/features/profile/domain/sign_in_with_google_use_case.dart';
import 'package:kuber/product/data/about.dart';
import 'package:kuber/env/app_env.dart';
import 'package:kuber/features/profile/data/prefs_settings_repository.dart';
import 'package:kuber/features/profile/data/supabase_auth_repository.dart';
import 'package:kuber/features/profile/data/supabase_feedback_repository.dart';
import 'package:kuber/features/profile/data/supabase_profile_sync_repository.dart';
import 'package:kuber/features/profile/domain/auth_repository.dart';
import 'package:kuber/features/profile/domain/feedback_repository.dart';
import 'package:kuber/features/profile/domain/profile_sync_repository.dart';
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
import 'package:kuber/features/onboarding/domain/complete_onboarding_use_case.dart';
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
import 'package:kuber/product/db/supabase.dart';
import 'package:kuber/product/service/device.service.dart';
import 'package:kuber/product/service/notification.service.dart';
import 'package:kuber/product/service/consent.service.dart';
import 'package:kuber/product/service/sms.service.dart';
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
  Provider<NotificationService>.value(value: NotificationService.instance),
  Provider<SMSService>.value(value: SMSService.instance),
  Provider<SupabaseService>.value(value: SupabaseService.instance),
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
  Provider<AuthRepository>(
    create:
        (c) => SupabaseAuthRepository(
          c.read<SupabaseService>().client,
          googleClientId: AppEnvironment().supaWebClientId,
        ),
  ),
  Provider<FeedbackRepository>(
    create: (c) => SupabaseFeedbackRepository(c.read<SupabaseService>().client),
  ),
  Provider<ProfileSyncRepository>(
    create:
        (c) => SupabaseProfileSyncRepository(
          c.read<SupabaseService>().client,
          device: c.read<DeviceInfoService>().getDeviceInfo,
          appVersion: appInfo.version,
        ),
  ),
  Provider<SettingsRepository>(
    create: (c) => PrefsSettingsRepository(c.read()),
  ),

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
  Provider<CompleteOnboardingUseCase>(
    create:
        (c) => CompleteOnboardingUseCase(users: c.read(), session: c.read()),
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
        ),
  ),
  Provider<UpdateTransactionUseCase>(
    create:
        (c) => UpdateTransactionUseCase(
          transactions: c.read(),
          accounts: c.read(),
          ensurePeriods: c.read(),
          runInTransaction: database.transaction,
        ),
  ),
  Provider<DeleteTransactionUseCase>(
    create:
        (c) => DeleteTransactionUseCase(
          transactions: c.read(),
          accounts: c.read(),
          runInTransaction: database.transaction,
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
  Provider<SignInWithGoogleUseCase>(
    create:
        (c) => SignInWithGoogleUseCase(
          auth: c.read(),
          users: c.read(),
          session: c.read(),
          profileSync: c.read(),
          settings: c.read(),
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
  Provider<DeleteLocalDataUseCase>(
    create:
        (c) => DeleteLocalDataUseCase(
          clearDatabase: database.clear,
          session: c.read(),
        ),
  ),

  // Notifiers
  ChangeNotifierProvider<ThemeNotifier>(
    create: (_) => ThemeNotifier(localManager),
  ),
];
