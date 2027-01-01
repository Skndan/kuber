import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:home_widget/home_widget.dart';
import 'package:provider/provider.dart';
import 'package:toastification/toastification.dart';
import 'package:kuber/app/di/app_providers.dart';
import 'package:kuber/app/refresh_on_resume.dart';
import 'package:kuber/app/router/app_router.dart';
import 'package:kuber/app/router/routes.dart';
import 'package:kuber/core/cache/local_manager.dart';
import 'package:kuber/core/logging/app_log.dart';
import 'package:kuber/core/notifier/theme_notifier.dart';
import 'package:kuber/core/responsive/responsive.builder.dart';
import 'package:kuber/features/profile/domain/schedule_reminder_use_case.dart';
import 'package:kuber/features/session/domain/session_repository.dart';
import 'package:kuber/features/widget/domain/sync_home_widget_use_case.dart';
import 'package:kuber/product/db/app_database.dart';
import 'package:kuber/product/analytics/analytics_event.dart';
import 'package:kuber/product/analytics/analytics_service.dart';
import 'package:kuber/product/service/notification.service.dart';

/*

MultiProvider
- All the base providers such as ThemeNotifier and Orientation providers will be added here

LayoutBuilder & OrientationBuilders
- These are responsible for screen sizes and orientations

SizeConfig
- To know screen size and orientation which was retrieved from LayoutBuilder and OrientationBuilder

*/

class MarkApp extends StatelessWidget {
  const MarkApp({super.key, required this.database});

  final AppDatabase database;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: appProviders(
        localManager: LocalManager.instance,
        database: database,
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
  StreamSubscription<Uri?>? _widgetClicks;
  StreamSubscription<String>? _reminderTaps;
  StreamSubscription<String>? _reminderOpens;
  String? _openingRoute;

  @override
  void initState() {
    super.initState();
    final session = context.read<SessionRepository>();
    _router = createRouter(isLoggedIn: () => session.isLoggedIn);
    if (!kIsWeb && Platform.isAndroid) {
      _widgetClicks = HomeWidget.widgetClicked.listen(_openFromWidget);
      HomeWidget.initiallyLaunchedFromHomeWidget().then(_openFromWidget);
      _syncWidget();
    }
    _reminderTaps = NotificationService.instance.taps.listen(_openRoute);
    _reminderOpens = NotificationService.instance.reminderOpens.listen(
      _onReminderOpened,
    );
    _restoreReminders();
    NotificationService.instance
        .launchRoute()
        .then((route) {
          final action =
              NotificationService.instance.takePendingReminderAction();
          if (action != null) _onReminderOpened(action);
          _openRoute(route);
        })
        .catchError((Object error) {
          AppLog.error('reminder', 'launch failed: $error');
        });
    if (AnalyticsService.isStarted) {
      AnalyticsService.instance.flushQueue();
    }
  }

  void _onReminderOpened(String action) {
    if (!AnalyticsService.isStarted) return;
    final analytics = AnalyticsService.instance;
    analytics.track(AnalyticsEvent.reminderOpened, {'action': action});
    analytics.noteExpenseSource('reminder');
  }

  void _openFromWidget(Uri? uri) {
    if (uri?.host != 'widget-settings') return;
    _openRoute(Routes.widgetSettings);
  }

  void _openRoute(String? route) {
    if (route == null || route.isEmpty || _openingRoute == route) return;
    _openingRoute = route;
    // On a cold start the router has no page to push onto until the first frame.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _openingRoute = null;
      if (!mounted || _router.state.matchedLocation == route) return;
      openRoute(_router, route);
    });
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  Future<void> _restoreReminders() async {
    try {
      await context.read<ScheduleReminderUseCase>().restore();
    } catch (error) {
      AppLog.error('reminder', 'restore failed: $error');
    }
  }

  /// Clears the last "saved" note and picks up renamed categories.
  Future<void> _syncWidget() async {
    if (kIsWeb || !Platform.isAndroid) return;
    try {
      await context.read<SyncHomeWidgetUseCase>()();
    } on Exception catch (error) {
      AppLog.error('widget', 'sync failed: $error');
    }
  }

  @override
  void dispose() {
    _widgetClicks?.cancel();
    _reminderTaps?.cancel();
    _reminderOpens?.cancel();
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RefreshOnResume(
      onRefresh: () {
        context.read<AppDatabase>().refreshStreams();
        if (AnalyticsService.isStarted) {
          AnalyticsService.instance.flushQueue();
        }
      },
      onHide: _syncWidget,
      child: ResponsiveBuilder(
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
      ),
    );
  }
}
