import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kuber/core/cache/local_manager.dart';
import 'package:kuber/features/transaction/domain/transaction_draft.dart';
import 'package:kuber/features/widget/data/prefs_widget_shortcut_repository.dart';
import 'package:kuber/features/widget/domain/home_widget_publisher.dart';
import 'package:kuber/features/widget/domain/sync_home_widget_use_case.dart';
import 'package:kuber/features/widget/presentation/widget_settings_view.dart';
import 'package:kuber/features/widget/presentation/widget_settings_viewmodel.dart';
import 'package:kuber/product/db/schema/account.schema.dart';
import 'package:provider/provider.dart';

import '../../support/fixture.dart';
import '../../support/form_app.dart';

class _FakePublisher implements HomeWidgetPublisher {
  @override
  Future<void> save(String key, String value) async {}

  @override
  Future<void> update() async {}

  WidgetPlacement where = WidgetPlacement.canAdd;
  var prompts = 0;

  @override
  Future<WidgetPlacement> placement() async => where;

  @override
  Future<void> addToHome() async => prompts++;
}

void main() {
  late _FakePublisher publisher;
  var asked = 0;
  setUp(() {
    publisher = _FakePublisher();
    asked = 0;
  });

  Future<(Fixture, WidgetSettingsViewModel)> openSettings(
    WidgetTester tester,
  ) async {
    final f = (await tester.runAsync(Fixture.create))!;
    await tester.runAsync(f.session.markLoggedIn);
    final cash = (await tester.runAsync(() => f.addAccount(balance: 100)))!;
    cash.accountType =
        AccountType()
          ..id = 2
          ..name = 'Cash';
    await tester.runAsync(() => f.accounts.save(cash, userId: f.userId));
    await tester.runAsync(() => f.addCategory(name: 'Food'));

    final shortcuts = PrefsWidgetShortcutRepository(LocalManager.instance);
    final model = WidgetSettingsViewModel(
      shortcuts: shortcuts,
      accounts: f.accounts,
      categories: f.categories,
      transactions: f.transactions,
      session: f.session,
      sync: SyncHomeWidgetUseCase(
        shortcuts: shortcuts,
        categories: f.categories,
        session: f.session,
        publisher: publisher,
      ),
      publisher: publisher,
      requestNotifications: () async {
        asked++;
        throw StateError('blocked');
      },
    );
    addTearDown(model.dispose);
    await pumpForm(
      tester,
      ChangeNotifierProvider.value(
        value: model,
        child: const WidgetSettingsView(),
      ),
    );
    await tester.runAsync(model.load.execute);
    await tester.pumpAndSettle();
    return (f, model);
  }

  Future<void> addTea(WidgetTester tester) async {
    await tester.tap(find.text('Add shortcut'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('shortcut-label')), 'Tea');
    await tester.enterText(find.byKey(const Key('shortcut-amount')), '15');
    await tester.pump();
    await tester.tap(find.text('Save shortcut'));
    await tester.pumpAndSettle();
  }

  testWidgets('with no shortcuts the preview invites the first', (
    tester,
  ) async {
    await openSettings(tester);
    expect(find.text('Add your first shortcut'), findsOneWidget);
    expect(find.text('0 of 4'), findsOneWidget);
    expect(find.text('Add to home screen'), findsNothing);
  });

  testWidgets('a saved shortcut shows in the preview and the list', (
    tester,
  ) async {
    await openSettings(tester);
    await addTea(tester);

    expect(find.text('Tea'), findsNWidgets(2));
    expect(find.text('₹15'), findsNWidgets(2));
    expect(find.text('Food · Cash'), findsOneWidget);
    expect(find.text('1 of 4'), findsOneWidget);
    // Asked once, and the shortcut stays even when that fails.
    expect(asked, 1);
  });

  testWidgets('the edit sheet deletes a shortcut', (tester) async {
    final (_, model) = await openSettings(tester);
    await addTea(tester);

    await tester.tap(find.text('Food · Cash'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();

    expect(model.shortcuts, isEmpty);
    expect(find.text('0 of 4'), findsOneWidget);
  });

  testWidgets('asks the launcher to add the widget, then says it is there', (
    tester,
  ) async {
    final (_, model) = await openSettings(tester);
    await addTea(tester);
    await tester.tap(find.text('Add to home screen'));
    await tester.pumpAndSettle();
    expect(publisher.prompts, 1);

    publisher.where = WidgetPlacement.added;
    await tester.runAsync(model.load.execute);
    await tester.pumpAndSettle();
    expect(find.text('Add to home screen'), findsNothing);
    expect(
      find.text('On your home screen. One tap saves the expense.'),
      findsOneWidget,
    );
  });

  testWidgets('a history suggestion can be pinned', (tester) async {
    final (f, model) = await openSettings(tester);
    final food = (await tester.runAsync(
      () => f.categories.getAll(f.userId),
    ))!.firstWhere((c) => c.name == 'Food');
    final cash =
        (await tester.runAsync(() => f.accounts.getAll(f.userId)))!.first;
    await tester.runAsync(() async {
      for (var i = 0; i < 2; i++) {
        await f.createTransactions([
          TransactionDraft(
            accountId: cash.id,
            categoryId: food.id,
            amount: rs(15),
            createdAt: DateTime.now(),
            merchant: 'Tea',
            paymentMode: 'Cash',
          ),
        ]);
      }
    });
    await tester.runAsync(model.load.execute);
    await tester.pumpAndSettle();

    expect(find.text('Tea'), findsOneWidget);
    await tester.tap(find.text('Pin'));
    await tester.pumpAndSettle();

    expect(model.shortcuts.single.label, 'Tea');
    expect(find.text('₹15'), findsWidgets);
  });
}
