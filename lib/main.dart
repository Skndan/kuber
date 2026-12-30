import 'package:kuber/features/session/domain/session_repository.dart';
import 'package:kuber/app/di/app_providers.dart';
import 'package:go_router/go_router.dart';
import 'package:kuber/app/router/app_router.dart';
import 'dart:async';

import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:freerasp/freerasp.dart';
import 'package:kuber/core/cache/local_manager.dart';
import 'package:kuber/core/notifier/theme_notifier.dart';
import 'package:kuber/core/responsive/responsive.builder.dart';
import 'package:kuber/env/app_env.dart';
import 'package:kuber/product/db/db.dart';
import 'package:kuber/product/db/supabase.dart';
import 'package:kuber/product/service/notification.service.dart';
import 'package:kuber/product/service/consent.service.dart';
import 'package:kuber/product/service/sms.service.dart';
import 'package:provider/provider.dart';
import 'package:toastification/toastification.dart';

import 'config/firebase_config.dart';

Future<void> main({AppEnvironment? appEnv}) async {
  WidgetsFlutterBinding.ensureInitialized();
  appEnv?.validate();

  // Consent Initializing
  await ConsentService.instance.init();

  // Setting up SharedPreferences
  await LocalManager.preferencesInit();

  // Database service
  await DatabaseService.instance.init();

  await Future.wait<dynamic>([
    // Firebase Initialization
    initFirebase(appEnv: appEnv),

    // Initialize Awesome Notifications
    NotificationService.instance.initialize(),

    // Event listener for SMS
    SMSService.instance.startSmsListener(),

    SupabaseService.instance.init(appEnv),
  ]);

  await _initializeTalsec();

  // Firebase Crashlytics
  FlutterError.onError = (errorDetails) {
    FirebaseCrashlytics.instance.recordFlutterFatalError(errorDetails);
  };
  // Pass all uncaught asynchronous errors that aren't handled by the Flutter framework to Crashlytics
  PlatformDispatcher.instance.onError = (error, stack) {
    FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
    return true;
  };

  runZonedGuarded(() {
    FlutterError.onError = (FlutterErrorDetails details) {
      catchUnhandledExceptions(details.exception, details.stack);
    };
  }, catchUnhandledExceptions);

  ///runZonedGuarded used to captures errors and handle them gracefully and prevents the app from crashing
  runApp(const MarkApp());
}

/// Initialize Talsec configuration for Android and iOS
Future<void> _initializeTalsec() async {
  final config = TalsecConfig(
    androidConfig: AndroidConfig(
      packageName: 'com.skndan.kuber',
      signingCertHashes: ['DA/8yl2qKWGOPIjTpPQyS+EDj6gpbZ0B1cPLU1BIe8Q='],
      supportedStores: ['com.sec.android.app.samsungapps'],
      malwareConfig: MalwareConfig(
        blacklistedPackageNames: [],
        suspiciousPermissions: [
          ['android.permission.CAMERA'],
          ['android.permission.READ_SMS', 'android.permission.READ_CONTACTS'],
        ],
      ),
    ),
    watcherMail: 'balaji.m@skndan.com',
    isProd: kReleaseMode,
  );

  await Talsec.instance.start(config);
}

void catchUnhandledExceptions(Object error, StackTrace? stack) {
  FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
  debugPrintStack(stackTrace: stack, label: error.toString());
}

/*

MultiProvider
- All the base providers such as ThemeNotifier and Orientation providers will be added here

LayoutBuilder & OrientationBuilders
- These are responsible for screen sizes and orientations

SizeConfig
- To know screen size and orientation which was retrieved from LayoutBuilder and OrientationBuilder

*/

class MarkApp extends StatelessWidget {
  const MarkApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: appProviders(
        localManager: LocalManager.instance,
        database: DatabaseService.instance,
      ),
      child: const _AppShell(),
    );
  }
}

class _AppShell extends StatefulWidget {
  const _AppShell();

  @override
  State<_AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<_AppShell> {
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    final session = context.read<SessionRepository>();
    _router = createRouter(isLoggedIn: () => session.isLoggedIn);
  }

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ResponsiveBuilder(
      child: ToastificationWrapper(
        config: ToastificationConfig(alignment: Alignment.bottomCenter),
        child: Consumer<ThemeNotifier>(
          builder: (context, themeNotifier, _) {
            return MaterialApp.router(
              title: "Kuber",
              // locale: context.locale,
              // localizationsDelegates: context.localizationDelegates,
              // supportedLocales: context.supportedLocales,
              routerConfig: _router,
              theme: themeNotifier.currentTheme,
              debugShowCheckedModeBanner: kDebugMode,
            );
          },
        ),
      ),
    );
  }
}
