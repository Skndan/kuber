import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kuber/app/router/routes.dart';

import '../../support/app_harness.dart';

void main() {
  Future<AppHarness> openMenu(WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final harness =
        (await tester.runAsync(() async {
          final harness = await AppHarness.create();
          await harness.session.start(userId: 'user', suid: 'device');
          await harness.session.markLoggedIn();
          return harness;
        }))!;
    addTearDown(harness.router.dispose);
    harness.router.go(Routes.profile);
    await tester.pumpWidget(harness.app);
    await tester.pumpAndSettle();
    return harness;
  }

  void expectAll(List<String> labels) {
    for (final label in labels) {
      expect(find.text(label), findsOneWidget, reason: label);
    }
  }

  testWidgets('menu groups every working item and hides unfinished ones', (
    tester,
  ) async {
    await openMenu(tester);

    expectAll([
      'Account',
      'Profile',
      'Security & Data',
      'Kuber Pro',
      'Money',
      'Categories',
      'Month cycle',
      'Preferences',
      'Dark Mode',
      'Notifications',
      'Home screen widget',
      'Support',
      'Help',
      'Invite a friend',
      'Rate App',
      'About App',
    ]);
    for (final label in [
      'Settings',
      'Language',
      'Budget Templates',
      'Scheduled Transactions',
    ]) {
      expect(find.text(label), findsNothing, reason: label);
    }
  });

  testWidgets('submenus hold the items moved out of the main menu', (
    tester,
  ) async {
    final harness = await openMenu(tester);

    Future<void> open(String label, List<String> items) async {
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
      expectAll(items);
      harness.router.pop();
      await tester.pumpAndSettle();
    }

    await open('Notifications', ['Daily Reminder', 'Budget Alerts']);
    await open('Help', ['FAQs', 'Feedback', 'Contact Us']);
    await open('About App', ['Terms', 'Privacy Policy']);
    await open('Security & Data', [
      'Enable Fingerprint Authentication',
      'Delete Local Data',
    ]);
  });

  testWidgets('daily reminder opens its sheet and budget alerts toggle', (
    tester,
  ) async {
    final harness = await openMenu(tester);
    await tester.tap(find.text('Notifications'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Budget Alerts'));
    await tester.pumpAndSettle();
    expect(harness.settings.budgetAlert, isTrue);
    expect(tester.widget<Switch>(find.byType(Switch)).value, isTrue);

    await tester.tap(find.text('Daily Reminder'));
    await tester.pumpAndSettle();
    expect(find.text('Enable Reminders'), findsOneWidget);
  });

  testWidgets('month cycle is picked from the main menu', (tester) async {
    final harness = await openMenu(tester);
    expect(find.text('1st · 1st to last day'), findsOneWidget);

    await tester.tap(find.text('Month cycle'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('5th'));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pumpAndSettle();

    expect(harness.settings.monthStartDay, 5);
    expect(find.text('5th · 5th to 4th'), findsOneWidget);
  });

  testWidgets('delete local data asks in a sheet and cancel keeps the data', (
    tester,
  ) async {
    final harness = await openMenu(tester);
    await tester.tap(find.text('Security & Data'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Delete Local Data'));
    await tester.pumpAndSettle();

    expect(find.byType(AlertDialog), findsNothing);
    expect(
      find.text('All the data stored on this device will be deleted.'),
      findsOneWidget,
    );

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    expect(
      find.text('All the data stored on this device will be deleted.'),
      findsNothing,
    );
    expect(harness.session.isLoggedIn, isTrue);
  });
}
