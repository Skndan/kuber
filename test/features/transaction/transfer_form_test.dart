import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:kuber/core/money/money.dart';
import 'package:kuber/features/transaction/domain/transaction_draft.dart';
import 'package:kuber/features/transaction/presentation/transaction_detail_view.dart';
import 'package:kuber/features/transaction/presentation/transaction_detail_viewmodel.dart';
import 'package:kuber/features/transaction/presentation/transaction_form.dart';
import 'package:kuber/features/transaction/presentation/transaction_viewmodel.dart';
import 'package:kuber/features/transaction/presentation/transfer_form.dart';
import 'package:kuber/features/transaction/presentation/widgets/transaction_tile.dart';
import 'package:kuber/product/db/schema/transaction.schema.dart';
import 'package:kuber/product/db/schema/transaction_kind.dart';
import 'package:provider/provider.dart';
import 'package:toastification/toastification.dart';

import '../../support/fixture.dart';
import '../../support/form_app.dart';

void main() {
  late Fixture f;
  late String cashId;
  late String cardId;

  Future<TransactionViewModel> viewModel() async {
    f = (await Fixture.create());
    cashId = (await f.addAccount(balance: 1000)).id;
    final card = await f.addAccount(balance: 0);
    card
      ..name = 'Card'
      ..id = card.id;
    await f.accounts.save(card, userId: f.userId);
    cardId = card.id;
    await f.addCategory();
    final model = TransactionViewModel(
      transactions: f.transactions,
      accounts: f.accounts,
      categories: f.categories,
      session: f.session,
      createTransactions: f.createTransactions,
      updateTransaction: f.updateTransaction,
    );
    return model;
  }

  Future<void> pick(WidgetTester tester, Key key, String name) async {
    await tester.tap(find.byKey(key));
    await tester.pumpAndSettle();
    await tester.tap(find.text(name).last);
    await tester.pumpAndSettle();
  }

  testWidgets('saving a transfer moves both balances', (tester) async {
    tester.view.physicalSize = const Size(1600, 4000);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);

    final model = (await tester.runAsync(viewModel))!;
    addTearDown(model.dispose);

    await pumpForm(
      tester,
      ChangeNotifierProvider.value(value: model, child: const TransferForm()),
    );
    await waitFor(tester, () async => model.initForm.completed);

    await tester.enterText(find.byType(TextField).first, '200');
    await tester.pump();
    await pick(tester, const Key('transfer-from'), 'Cash');
    await pick(tester, const Key('transfer-to'), 'Card');
    await tester.tap(find.text('Save'));
    await waitFor(tester, () async {
      final rows =
          await tester.runAsync(
            () => f.transactions.watchAll(f.userId).first,
          );
      return rows != null && rows.isNotEmpty;
    });

    final cash = (await tester.runAsync(() => f.account(cashId)))!;
    final card = (await tester.runAsync(() => f.account(cardId)))!;
    expect(cash.balance, rs(800));
    expect(card.balance, rs(200));
  });

  testWidgets('Save stays disabled for the same account', (tester) async {
    tester.view.physicalSize = const Size(1600, 4000);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);

    final model = (await tester.runAsync(viewModel))!;
    addTearDown(model.dispose);

    await pumpForm(
      tester,
      ChangeNotifierProvider.value(value: model, child: const TransferForm()),
    );
    await waitFor(tester, () async => model.initForm.completed);

    await tester.enterText(find.byType(TextField).first, '50');
    await tester.pump();
    await pick(tester, const Key('transfer-from'), 'Cash');
    await pick(tester, const Key('transfer-to'), 'Cash');

    final save = tester.widget<ElevatedButton>(
      find.widgetWithText(ElevatedButton, 'Save'),
    );
    expect(save.onPressed, isNull);
  });

  testWidgets('transfer tiles and details render without a category', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1600, 4000);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);

    late Transaction tx;
    await tester.runAsync(() async {
      f = await Fixture.create();
      cashId = (await f.addAccount(balance: 1000)).id;
      cardId = (await f.addAccount(balance: 0)).id;
      final card = await f.account(cardId);
      card.name = 'Card';
      await f.accounts.save(card, userId: f.userId);
      await f.createTransactions([
        TransactionDraft(
          kind: TransactionKind.transfer,
          accountId: cashId,
          toAccountId: cardId,
          amount: rs(200),
          createdAt: f.midMonth,
        ),
      ]);
      tx = (await f.transactions.watchAll(f.userId).first).single;
    });

    await tester.pumpWidget(
      MaterialApp(home: Scaffold(body: TransactionTile(transaction: tx))),
    );
    expect(find.textContaining('→'), findsOneWidget);

    final model = TransactionDetailViewModel(
      deleteTransaction: f.deleteTransaction,
    );
    addTearDown(model.dispose);
    final router = GoRouter(
      routes: [
        GoRoute(path: '/', builder: (_, _) => const Text('Home')),
        GoRoute(
          path: '/detail',
          builder:
              (_, _) => ChangeNotifierProvider.value(
                value: model,
                child: TransactionDetail(transaction: tx),
              ),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ToastificationWrapper(child: MaterialApp.router(routerConfig: router)),
    );
    router.push('/detail');
    await tester.pumpAndSettle();
    expect(find.textContaining('→'), findsWidgets);
  });

  testWidgets('editing a refund keeps it a refund', (tester) async {
    tester.view.physicalSize = const Size(1600, 4000);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);

    late Transaction refund;
    late TransactionViewModel model;
    await tester.runAsync(() async {
      f = await Fixture.create();
      cashId = (await f.addAccount(balance: 1000)).id;
      final rent = await f.addCategory();
      await f.createTransactions([
        TransactionDraft(
          accountId: cashId,
          categoryId: rent.id,
          amount: rs(200),
          createdAt: f.midMonth,
        ),
        TransactionDraft(
          kind: TransactionKind.refund,
          accountId: cashId,
          categoryId: rent.id,
          amount: rs(50),
          createdAt: f.midMonth,
        ),
      ]);
      refund = (await f.transactions.watchAll(f.userId).first).firstWhere(
        (t) => t.kind == TransactionKind.refund,
      );
      model = TransactionViewModel(
        transactions: f.transactions,
        accounts: f.accounts,
        categories: f.categories,
        session: f.session,
        createTransactions: f.createTransactions,
        updateTransaction: f.updateTransaction,
      );
    });
    addTearDown(model.dispose);

    await pumpForm(
      tester,
      ChangeNotifierProvider.value(
        value: model,
        child: TransactionForm(transaction: refund),
      ),
    );
    await waitFor(tester, () async => model.initForm.completed);
    await tester.enterText(find.text('₹50'), '₹40');
    await tester.pump();
    await tester.tap(find.text('Finish'));
    await waitFor(tester, () async {
      final rows = await tester.runAsync(
        () => f.transactions.watchAll(f.userId).first,
      );
      return rows?.any((t) => t.amount == rs(40)) ?? false;
    });
    final edited = (await tester.runAsync(() => f.transactions.get(refund.id)))!;
    expect(edited.kind, TransactionKind.refund);
    expect(edited.amount, const Money(4000));
  });
}
