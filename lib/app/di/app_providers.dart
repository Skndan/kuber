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

  // Notifiers
  ChangeNotifierProvider<ThemeNotifier>(create: (_) => ThemeNotifier()),
];
