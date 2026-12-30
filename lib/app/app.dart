import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:toastification/toastification.dart';
import 'package:kuber/app/di/app_providers.dart';
import 'package:kuber/app/router/app_router.dart';
import 'package:kuber/core/cache/local_manager.dart';
import 'package:kuber/core/notifier/theme_notifier.dart';
import 'package:kuber/core/responsive/responsive.builder.dart';
import 'package:kuber/features/session/domain/session_repository.dart';
import 'package:kuber/product/db/app_database.dart';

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
