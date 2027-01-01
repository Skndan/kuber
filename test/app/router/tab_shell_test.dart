import 'package:kuber/app/router/view_model_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:kuber/app/router/app_router.dart';
import 'package:kuber/app/router/routes.dart';
import 'package:kuber/features/session/presentation/tab_shell.dart';

void main() {
  GoRouter buildRouter() => GoRouter(
    initialLocation: Routes.home,
    routes: [
      tabShellRoute(
        builder:
            (_, state, child) =>
                TabShell(location: state.matchedLocation, child: child),
        routes: [
          for (final tab in Routes.tabs)
            pageRoute(tab, (_, _) => Text('page $tab'), isTab: true),
        ],
      ),
      GoRoute(
        path: Routes.profile,
        builder: (_, _) => const Scaffold(body: Text('pushed')),
      ),
    ],
  );

  testWidgets('each tab shows its page', (tester) async {
    final router = buildRouter();
    addTearDown(router.dispose);
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    expect(find.text('page /home'), findsOneWidget);

    const labels = {
      'Transactions': Routes.transactions,
      'Accounts': Routes.accounts,
      'Budget': Routes.budget,
      'Home': Routes.home,
    };
    for (final entry in labels.entries) {
      await tester.tap(find.byKey(ValueKey(entry.key)));
      await tester.pumpAndSettle();
      expect(find.text('page ${entry.value}'), findsOneWidget);
      final bar = tester.widget<BottomNavigationBar>(
        find.byType(BottomNavigationBar),
      );
      expect(bar.currentIndex, Routes.tabs.indexOf(entry.value));
    }
  });

  testWidgets('a pushed page covers the bottom bar', (tester) async {
    final router = buildRouter();
    addTearDown(router.dispose);
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));

    router.push(Routes.profile);
    await tester.pumpAndSettle();
    expect(find.text('pushed'), findsOneWidget);
    expect(find.byType(BottomNavigationBar), findsNothing);

    router.pop();
    await tester.pumpAndSettle();
    expect(find.byType(BottomNavigationBar), findsOneWidget);
  });

  testWidgets('a notification can open a tab from a pushed page', (
    tester,
  ) async {
    final router = buildRouter();
    addTearDown(router.dispose);
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    openRoute(router, Routes.profile);
    await tester.pumpAndSettle();
    expect(find.text('pushed'), findsOneWidget);

    openRoute(router, Routes.transactions);
    await tester.pumpAndSettle();
    expect(find.text('page /transactions'), findsOneWidget);
  });
}
