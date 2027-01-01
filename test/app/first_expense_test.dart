import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kuber/core/money/money.dart';

import '../support/app_harness.dart';
import '../support/form_app.dart';

Future<void> _start(WidgetTester tester, AppHarness harness) async {
  tester.view.physicalSize = const Size(800, 1600);
  tester.view.devicePixelRatio = 1;
  await tester.binding.setSurfaceSize(const Size(800, 1600));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  tester.platformDispatcher.accessibilityFeaturesTestValue =
      const FakeAccessibilityFeatures(disableAnimations: true);
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);

  await tester.pumpWidget(harness.app);
  await tester.pump();
  await tester.tap(find.text('Start managing'));
  await waitFor(
    tester,
    () async =>
        find.text('How would you want us to call you?').evaluate().isNotEmpty,
  );
  await tester.enterText(find.byType(TextField), 'Balaji');
  await tester.pump();
  await tester.tap(find.text('Continue'));
  await waitFor(
    tester,
    () async => find.text('What best describes you?').evaluate().isNotEmpty,
  );
}

Future<void> _answerQuiz(WidgetTester tester) async {
  Future<void> pick(String label) async {
    final finder = find.text(label).first;
    await tester.ensureVisible(finder);
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  await pick('Student');
  await pick('Track spending');
  await tester.tap(find.text('Continue'));
  await tester.pumpAndSettle();
  await pick('Trip');
  await pick('₹2,000');
  await pick('Notes or a sheet');
  await pick('Exactly');
  await pick('Never');
  await pick('I forget');
  await pick('Cash');
  await pick('One');
  await pick('None');
  await pick('No');
  await pick('Right away');
  await pick('Never');
  await pick('Groceries');
  await tester.tap(find.text('Continue'));
  await tester.pumpAndSettle();
  await pick('Prefer not to say');
  await pick('The 1st');
  await pick('30 seconds');

  await tester.tap(find.text('Continue'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Show me my plan'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Start my plan'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('first open through the first expense', (tester) async {
    final harness = (await tester.runAsync(AppHarness.create))!;
    addTearDown(harness.router.dispose);
    await _start(tester, harness);
    await _answerQuiz(tester);

    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, '8000');
    await tester.pump();
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Groceries').last);
    await tester.pump();
    await tester.tap(find.text('Cash').last);
    await tester.pump();
    await tester.enterText(find.widgetWithText(TextField, 'Amount'), '240');
    await tester.pump();
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('7 PM'));
    await tester.pump();
    await tester.tap(find.text('Remind me'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Open Kuber'));
    await waitFor(tester, () async => harness.session.isLoggedIn);
    await settleToast(tester);

    final accounts =
        (await tester.runAsync(
          () => harness.accounts.getAll(harness.session.userId),
        ))!;
    expect(accounts.single.name, 'Cash');
    final txs =
        (await tester.runAsync(
          () => harness.transactions.watchAll(harness.session.userId).first,
        ))!;
    expect(txs.single.amount, const Money.rupees(240));
    expect(txs.single.category!.name, 'Groceries');
    await waitFor(
      tester,
      () async => find.text('Recent transactions').evaluate().isNotEmpty,
    );
    expect(find.text('Hi, Balaji👋'), findsOneWidget);
  });

  testWidgets('quiz then skip every setup step still reaches home', (
    tester,
  ) async {
    final harness = (await tester.runAsync(AppHarness.create))!;
    addTearDown(harness.router.dispose);
    await _start(tester, harness);
    await _answerQuiz(tester);

    await tester.pumpAndSettle();
    for (var i = 0; i < 4; i++) {
      await tester.tap(find.text('Skip'));
      await tester.pumpAndSettle();
    }
    await tester.tap(find.text('Open Kuber'));
    await waitFor(tester, () async => harness.session.isLoggedIn);
    await settleToast(tester);
    final accounts =
        (await tester.runAsync(
          () => harness.accounts.getAll(harness.session.userId),
        ))!;
    expect(accounts.single.name, 'Cash');
    expect(accounts.single.balance, Money.zero);
    expect(find.text('Hi, Balaji👋'), findsOneWidget);
  });
}
