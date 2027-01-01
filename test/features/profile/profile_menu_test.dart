import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kuber/app/router/routes.dart';
import 'package:kuber/product/components/ui/logo.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../support/app_harness.dart';
import '../../support/fake_lock.dart';
import '../../support/form_app.dart';

void main() {
  Future<AppHarness> openMenu(WidgetTester tester, {FakeLock? lock}) async {
    tester.view.physicalSize = const Size(800, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    PackageInfo.setMockInitialValues(
      appName: 'Kuber',
      packageName: 'com.skndan.kuber',
      version: '2.0.0',
      buildNumber: '2',
      buildSignature: '',
    );

    final harness =
        (await tester.runAsync(() async {
          final harness = await AppHarness.create(lock: lock);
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
      'Usage analytics',
      'Home screen widget',
      'Support',
      'Help',
      'Invite a friend',
      'Rate App',
      'About App',
      'Version 2.0.0',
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

  testWidgets('fingerprint lock stays off when the device has no biometrics', (
    tester,
  ) async {
    final harness = await openMenu(
      tester,
      lock: FakeLock(isEnabled: false, supported: false),
    );
    await tester.tap(find.text('Security & Data'));
    await tester.pumpAndSettle();

    final tile = tester.widget<SwitchListTile>(find.byType(SwitchListTile));
    expect(tile.onChanged, isNull);
    expect(
      find.text('Set up fingerprint or Face ID in your device settings first.'),
      findsOneWidget,
    );

    await tester.tap(find.text('Enable Fingerprint Authentication'));
    await tester.pumpAndSettle();
    expect(harness.settings.appLock, isFalse);
  });

  testWidgets('fingerprint lock stays off when authentication is cancelled', (
    tester,
  ) async {
    final harness = await openMenu(
      tester,
      lock: FakeLock(isEnabled: false, ok: false),
    );
    await tester.tap(find.text('Security & Data'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Enable Fingerprint Authentication'));
    await tester.pumpAndSettle();
    await settleToast(tester);

    expect(harness.lock.authenticateCalls, 1);
    expect(harness.settings.appLock, isFalse);
    expect(tester.widget<Switch>(find.byType(Switch)).value, isFalse);
  });

  testWidgets('fingerprint lock turns on after biometric authentication', (
    tester,
  ) async {
    final harness = await openMenu(tester, lock: FakeLock(isEnabled: false));
    await tester.tap(find.text('Security & Data'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Enable Fingerprint Authentication'));
    await tester.pumpAndSettle();

    expect(harness.lock.authenticateCalls, 1);
    expect(harness.settings.appLock, isTrue);
    expect(tester.widget<Switch>(find.byType(Switch)).value, isTrue);
  });

  testWidgets('header centers the Kuber logo and fades the name on scroll', (
    tester,
  ) async {
    await openMenu(tester);

    expect(find.byType(Logo), findsOneWidget);
    expect(find.text('Kuber'), findsOneWidget);
    expect(
      tester.widget<Opacity>(find.widgetWithText(Opacity, 'Kuber')).opacity,
      1,
    );

    await tester.drag(find.byType(ListView), const Offset(0, -400));
    await tester.pumpAndSettle();

    expect(find.byType(Logo), findsOneWidget);
    expect(
      tester.widget<Opacity>(find.widgetWithText(Opacity, 'Kuber')).opacity,
      0,
    );
  });
}
