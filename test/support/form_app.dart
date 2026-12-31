import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:kuber/product/theme/material_theme.dart';
import 'package:toastification/toastification.dart';

/// Pumps [form] above a parent route so a successful save can pop.
Future<GoRouter> pumpForm(WidgetTester tester, Widget form) async {
  tester.view.physicalSize = const Size(1600, 4000);
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);

  final router = GoRouter(
    initialLocation: '/form',
    routes: [
      GoRoute(
        path: '/',
        builder: (_, _) => const Scaffold(body: Text('home')),
        routes: [GoRoute(path: 'form', builder: (_, _) => form)],
      ),
    ],
  );
  addTearDown(router.dispose);

  await tester.pumpWidget(
    ToastificationWrapper(
      child: MaterialApp.router(
        theme: MaterialTheme().light(),
        routerConfig: router,
      ),
    ),
  );
  await tester.pumpAndSettle();
  return router;
}

Future<void> waitFor(
  WidgetTester tester,
  Future<bool> Function() done,
) async {
  for (var i = 0; i < 20; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pump();
    if (await done()) return;
  }
}

Future<void> settleToast(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(seconds: 4));
}
