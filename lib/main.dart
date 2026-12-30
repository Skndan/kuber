import 'package:kuber/app/app.dart';
import 'dart:async';

import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:freerasp/freerasp.dart';
import 'package:kuber/core/cache/local_manager.dart';
import 'package:kuber/env/app_env.dart';
import 'package:kuber/product/db/app_database.dart';
import 'package:kuber/product/db/supabase.dart';
import 'package:kuber/product/service/notification.service.dart';
import 'package:kuber/product/service/consent.service.dart';
import 'package:kuber/product/service/sms.service.dart';

import 'config/firebase_config.dart';

Future<void> main({AppEnvironment? appEnv}) async {
  WidgetsFlutterBinding.ensureInitialized();
  appEnv?.validate();

  // Consent Initializing
  await ConsentService.instance.init();

  // Setting up SharedPreferences
  await LocalManager.preferencesInit();

  // Database service
  final database = await AppDatabase.open();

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
  runApp(MarkApp(database: database));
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
