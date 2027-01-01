import 'dart:io';

import 'package:kuber/app/app.dart';

import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:freerasp/freerasp.dart';
import 'package:home_widget/home_widget.dart';
import 'package:kuber/core/cache/local_manager.dart';
import 'package:kuber/core/logging/app_log.dart';
import 'package:kuber/env/app_env.dart';
import 'package:kuber/features/widget/widget_background.dart';
import 'package:kuber/product/db/app_database.dart';
import 'package:kuber/product/service/fcm.service.dart';
import 'package:kuber/product/service/notification.service.dart';
import 'package:kuber/product/analytics/analytics_service.dart';
import 'package:kuber/product/service/consent.service.dart';
import 'package:kuber/product/service/purchases.service.dart';

import 'config/firebase_config.dart';

Future<void> main({AppEnvironment? appEnv}) async {
  WidgetsFlutterBinding.ensureInitialized();
  appEnv?.validate();

  await ConsentService.instance.init();
  await LocalManager.preferencesInit();

  if (Platform.isAndroid) {
    await HomeWidget.registerInteractivityCallback(widgetBackgroundCallback);
  }

  final database = await AppDatabase.open();

  await Future.wait<dynamic>([
    initFirebase(appEnv: appEnv),
    NotificationService.instance.initialize(),
  ]);

  try {
    await AnalyticsService.start(mixpanelToken: appEnv?.mixpanelToken ?? '');
  } catch (error) {
    AppLog.error('analytics', 'failed to start: $error');
  }

  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
  try {
    if (!kIsWeb && Platform.isIOS) {
      await FirebaseMessaging.instance
          .setForegroundNotificationPresentationOptions(
            alert: true,
            badge: true,
            sound: true,
          );
    }
    await FcmService.instance.start();
  } catch (error) {
    AppLog.error('fcm', 'listener failed: $error');
  }

  final apiKey = appEnv?.revenueCatApiKey ?? '';
  if (Platform.isAndroid && apiKey.isNotEmpty) {
    if (kReleaseMode && apiKey.startsWith('test_')) {
      throw StateError(
        'Test Store RevenueCat key cannot ship in a release build',
      );
    }
    await const PurchasesService().configure(apiKey);
  }

  await _initializeTalsec();

  FlutterError.onError = (errorDetails) {
    FirebaseCrashlytics.instance.recordFlutterFatalError(errorDetails);
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
    return true;
  };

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
