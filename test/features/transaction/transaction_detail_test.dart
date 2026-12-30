import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:kuber/features/transaction/domain/transaction_draft.dart';
import 'package:kuber/features/transaction/presentation/transaction_detail_view.dart';
import 'package:kuber/features/transaction/presentation/transaction_detail_viewmodel.dart';
import 'package:kuber/product/db/schema/transaction.schema.dart';
import 'package:provider/provider.dart';
import 'package:toastification/toastification.dart';

import '../../support/fixture.dart';

void main() {
  late Fixture f;
  late Transaction tx;
  late TransactionDetailViewModel model;

  Future<void> open(WidgetTester tester) async {
    f = (await tester.runAsync(Fixture.create))!;
    tx =
        (await tester.runAsync(() async {
          final account = await f.addAccount(balance: 1000);
          final category = await f.addCategory();
          await f.createTransactions([
            TransactionDraft(
              accountId: account.id,
              categoryId: category.id,
              amount: rs(200),
              createdAt: f.midMonth,
            ),
          ]);
          return (await f.transactions.watchAll(f.userId).first).single;
        }))!;
    model = TransactionDetailViewModel(deleteTransaction: f.deleteTransaction);
    addTearDown(model.dispose);
    final router = GoRouter(
      routes: [
        GoRoute(path: '/', builder: (_, _) => const Text('Home page')),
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
    await tester.tap(find.byTooltip('Delete'));
    await tester.pumpAndSettle();
  }

  Future<void> confirm(WidgetTester tester) async {
    await tester.tap(find.widgetWithText(TextButton, 'Delete'));
    for (var i = 0; i < 40 && model.delete.result == null; i++) {
      await tester.pump();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
    }
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }

  Future<void> finish(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  }

  Future<int> balance(WidgetTester tester) async =>
      (await tester.runAsync(() => f.account(tx.account!.id)))!.balance.paise ~/
      100;

  testWidgets('confirming deletes and goes back', (tester) async {
    await open(tester);
    await confirm(tester);
    expect(find.text('Home page'), findsOneWidget);
    expect(await balance(tester), 1000);
    await finish(tester);
  });

  testWidgets('cancelling keeps the transaction', (tester) async {
    await open(tester);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.byType(TransactionDetail), findsOneWidget);
    expect(await balance(tester), 800);
  });

  testWidgets('a failed delete stays on the page', (tester) async {
    await open(tester);
    await tester.runAsync(() => f.deleteTransaction(tx.id));
    await confirm(tester);
    expect(model.delete.error, isTrue);
    expect(find.byType(TransactionDetail), findsOneWidget);
    await finish(tester);
  });
}
