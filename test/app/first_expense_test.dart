import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kuber/app/router/routes.dart';
import 'package:kuber/core/money/money.dart';
import 'package:kuber/features/account/presentation/account_types.dart';
import 'package:kuber/features/onboarding/presentation/category_collection_view.dart';

import '../support/app_harness.dart';
import '../support/form_app.dart';

void main() {
  testWidgets('first open through the first expense', (tester) async {
    tester.view.physicalSize = const Size(1600, 4000);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);

    final harness = (await tester.runAsync(AppHarness.create))!;
    addTearDown(harness.router.dispose);

    await tester.pumpWidget(harness.app);
    await tester.pump();
    expect(find.text('Start Now'), findsOneWidget);

    await tester.tap(find.text('Start Now'));
    await waitFor(
      tester,
      () async => find.text('SKIP').evaluate().isNotEmpty,
    );
    expect(find.text('SKIP'), findsOneWidget);

    await tester.tap(find.text('SKIP'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('START'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Student'));
    await tester.pump();
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Track spending'));
    await tester.pump();
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Groceries'));
    await tester.tap(find.text('Food & Dining'));
    await tester.pump();
    await tester.tap(find.text('Continue'));
    await waitFor(
      tester,
      () async => find.text('Please select the categories').evaluate().isNotEmpty,
    );

    for (final name in [
      'Groceries',
      'Fruits',
      'Dairy',
      'Dining Out',
      'Coffee & Snacks',
      'Takeaways',
    ]) {
      final tile = find.descendant(
        of: find.byType(CategoryCollectionView),
        matching: find.text(name),
      );
      await tester.ensureVisible(tile);
      await tester.tap(tile);
      await tester.pump();
    }
    await tester.tap(find.text("Let's Go!"));
    await waitFor(
      tester,
      () async =>
          ((await tester.runAsync(
                () => harness.categories.getAll(harness.session.userId),
              )) ??
              [])
          .length >=
          6,
    );
    await tester.pump();
    _drainExceptions(tester);

    // shortcut: YayView uses InAppWebView, drive the home route when the web view cannot start in widget tests
    harness.router.go(Routes.home);
    await tester.pump();
    _drainExceptions(tester);
    // YayView still fires a 1s reload after dispose.
    await tester.pump(const Duration(seconds: 1));
    _drainExceptions(tester);
    await tester.pump(const Duration(seconds: 5));
    _drainExceptions(tester);
    expect(find.text('Add an Account'), findsOneWidget);

    await tester.tap(find.text('Add an Account'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(FormBuilderDropdown<AccountTypeList>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cash').last);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextField, 'e.g., Cash on Hand, Bank, Card'),
      'Wallet',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Current Balance'),
      '1000',
    );
    await tester.tap(find.text('Save Account'));
    await waitFor(
      tester,
      () async =>
          (await tester.runAsync(
            () => harness.accounts.getAll(harness.session.userId),
          ))!.isNotEmpty,
    );
    await settleToast(tester);
    await waitFor(
      tester,
      () async => find.text('Add new').evaluate().isNotEmpty,
    );

    await tester.tap(find.text('Add new'));
    await tester.pumpAndSettle();
    final categoryName =
        (await tester.runAsync(
          () => harness.categories.getAll(harness.session.userId),
        ))!.first.name;
    await tester.tap(find.text(categoryName));
    await tester.pump();
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, '200');
    await tester.pump();
    await tester.tap(find.text('Finish'));
    await waitFor(
      tester,
      () async =>
          (await tester.runAsync(
            () => harness.transactions.watchAll(harness.session.userId).first,
          ))!.isNotEmpty,
    );
    await settleToast(tester);

    final txs =
        (await tester.runAsync(
          () => harness.transactions.watchAll(harness.session.userId).first,
        ))!;
    expect(txs, hasLength(1));
    expect(txs.single.amount, const Money(20000));
    final account =
        (await tester.runAsync(
          () => harness.accounts.getAll(harness.session.userId),
        ))!.single;
    expect(account.balance, const Money(80000));

    await waitFor(
      tester,
      () async => find.text('Recent Expenses').evaluate().isNotEmpty,
    );
    expect(find.text(txs.single.category!.name), findsWidgets);
    expect(find.textContaining('200', findRichText: true), findsWidgets);
  });
}

void _drainExceptions(WidgetTester tester) {
  while (tester.takeException() != null) {}
}
