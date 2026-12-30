import 'package:kuber/features/home/domain/get_budget_summary_use_case.dart';
import 'package:kuber/features/transaction/domain/create_transactions_use_case.dart';
import 'package:kuber/features/transaction/domain/update_transaction_use_case.dart';
import 'package:kuber/features/budget/domain/apply_transaction_to_budgets_use_case.dart';
import 'package:kuber/features/budget/domain/save_budget_categories_use_case.dart';
import 'package:kuber/features/budget/domain/save_budget_use_case.dart';
import 'package:kuber/features/budget/data/isar_budget_repository.dart';
import 'package:kuber/features/budget/domain/budget_repository.dart';
import 'package:kuber/features/transaction/data/isar_transaction_repository.dart';
import 'package:kuber/features/transaction/domain/transaction_repository.dart';
import 'package:kuber/features/account/data/isar_account_repository.dart';
import 'package:kuber/features/account/domain/account_repository.dart';
import 'package:kuber/features/onboarding/domain/complete_onboarding_use_case.dart';
import 'package:kuber/features/session/domain/start_session_use_case.dart';
import 'package:kuber/features/category/data/isar_category_repository.dart';
import 'package:kuber/features/category/domain/category_repository.dart';
import 'package:kuber/features/onboarding/data/consent_repository_impl.dart';
import 'package:kuber/features/onboarding/domain/consent_repository.dart';
import 'package:kuber/features/session/data/isar_user_repository.dart';
import 'package:kuber/features/session/data/prefs_session_repository.dart';
import 'package:kuber/features/session/domain/session_repository.dart';
import 'package:kuber/features/session/domain/user_repository.dart';
import 'package:kuber/features/session/data/app_lock_service.dart';
import 'package:kuber/features/session/domain/unlock_app_use_case.dart';
import 'package:kuber/core/cache/local_manager.dart';
import 'package:kuber/core/notifier/theme_notifier.dart';
import 'package:kuber/product/db/db.dart';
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
  required DatabaseService database,
}) => [
  // Services
  Provider<LocalManager>.value(value: localManager),
  Provider<DatabaseService>.value(value: database),
  Provider<ConsentService>.value(value: ConsentService.instance),
  Provider<NotificationService>.value(value: NotificationService.instance),
  Provider<SMSService>.value(value: SMSService.instance),
  Provider<SupabaseService>.value(value: SupabaseService.instance),
  Provider<DeviceInfoService>.value(value: DeviceInfoService.instance),
  Provider<AppLock>(create: (c) => AppLockService(c.read())),

  // Repositories
  Provider<SessionRepository>(create: (c) => PrefsSessionRepository(c.read())),
  Provider<UserRepository>(create: (c) => IsarUserRepository(c.read())),
  Provider<CategoryRepository>(create: (c) => IsarCategoryRepository(c.read())),
  Provider<ConsentRepository>(
    create: (c) => ConsentRepositoryImpl(c.read<ConsentService>()),
  ),
  Provider<AccountRepository>(create: (c) => IsarAccountRepository(c.read())),
  Provider<BudgetRepository>(create: (c) => IsarBudgetRepository(c.read())),
  Provider<TransactionRepository>(
    create: (c) => IsarTransactionRepository(c.read()),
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
          transactions: c.read(),
          session: c.read(),
          runInTransaction: database.write,
        ),
  ),
  Provider<ApplyTransactionToBudgetsUseCase>(
    create:
        (c) => ApplyTransactionToBudgetsUseCase(
          budgets: c.read(),
          runInTransaction: database.write,
        ),
  ),
  Provider<SaveBudgetCategoriesUseCase>(
    create:
        (c) => SaveBudgetCategoriesUseCase(
          budgets: c.read(),
          transactions: c.read(),
          session: c.read(),
          runInTransaction: database.write,
        ),
  ),
  Provider<CreateTransactionsUseCase>(
    create:
        (c) => CreateTransactionsUseCase(
          transactions: c.read(),
          accounts: c.read(),
          applyToBudgets: c.read(),
          session: c.read(),
          runInTransaction: database.write,
        ),
  ),
  Provider<UpdateTransactionUseCase>(
    create:
        (c) => UpdateTransactionUseCase(
          transactions: c.read(),
          accounts: c.read(),
          applyToBudgets: c.read(),
          session: c.read(),
          runInTransaction: database.write,
        ),
  ),
  Provider<GetBudgetSummaryUseCase>(
    create:
        (c) => GetBudgetSummaryUseCase(
          budgets: c.read(),
          transactions: c.read(),
          session: c.read(),
        ),
  ),

  // Notifiers
  ChangeNotifierProvider<ThemeNotifier>(create: (_) => ThemeNotifier()),
];
