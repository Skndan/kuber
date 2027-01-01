import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kuber/features/transaction/domain/transaction_draft.dart';
import 'package:kuber/features/transaction/presentation/transaction_form.dart';
import 'package:kuber/features/transaction/presentation/transaction_viewmodel.dart';
import 'package:kuber/product/db/schema/category.schema.dart';
import 'package:kuber/product/db/schema/transaction.schema.dart';
import 'package:provider/provider.dart';

import '../../support/fixture.dart';
import '../../support/form_app.dart';

Future<TransactionViewModel> openEditForm(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1600, 4000);
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);

  final f = (await tester.runAsync(Fixture.create))!;
  final Transaction tx =
      (await tester.runAsync(() async {
        final account = await f.addAccount();
        final category = await f.addCategory();
        await f.addCategory(name: 'Food');
        return f.transactions.create(
          TransactionDraft(
            accountId: account.id,
            categoryId: category.id,
            amount: rs(200),
            createdAt: DateTime(2026, 1, 10),
            merchant: 'Landlord',
            description: 'January',
          ),
          userId: f.userId,
        );
      }))!;
  final model = TransactionViewModel(
    transactions: f.transactions,
    accounts: f.accounts,
    categories: f.categories,
    session: f.session,
    createTransactions: f.createTransactions,
    updateTransaction: f.updateTransaction,
  );
  addTearDown(model.dispose);

  await tester.pumpWidget(
    MaterialApp(
      home: ChangeNotifierProvider.value(
        value: model,
        child: TransactionForm(transaction: tx),
      ),
    ),
  );
  for (var i = 0; i < 20 && !model.initForm.completed; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pump();
  }
  await tester.pumpAndSettle();
  return model;
}

void main() {
  testWidgets('editing keeps the optional fields', (tester) async {
    await openEditForm(tester);
    expect(find.text('₹200'), findsOneWidget);
    expect(find.text('Landlord'), findsOneWidget);
    expect(find.text('January'), findsOneWidget);
  });

  testWidgets('changing the category keeps what was typed', (tester) async {
    final model = await openEditForm(tester);
    await tester.enterText(find.text('₹200'), '₹250');
    await tester.pump();

    await tester.tap(find.byTooltip('Change category'));
    await tester.pumpAndSettle();
    expect(find.text('Change category'), findsOneWidget);
    expect(find.text('Next'), findsNothing);

    await tester.tap(find.text('Food'));
    await tester.pumpAndSettle();
    expect(model.selectedCategories.single.name, 'Food');
    expect(find.textContaining('Food'), findsOneWidget);
    expect(find.text('₹250'), findsOneWidget);
    expect(find.text('Landlord'), findsOneWidget);
  });

  testWidgets('a zero amount cannot be saved', (tester) async {
    await openEditForm(tester);
    ElevatedButton finish() => tester.widget<ElevatedButton>(
      find.ancestor(
        of: find.text('Finish'),
        matching: find.byType(ElevatedButton),
      ),
    );
    expect(finish().onPressed, isNotNull);
    await tester.enterText(find.text('₹200'), '₹0');
    await tester.pump();
    expect(finish().onPressed, isNull);
  });

  testWidgets('creating an expense updates the account balance', (tester) async {
    tester.view.physicalSize = const Size(1600, 4000);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);

    final f = (await tester.runAsync(Fixture.create))!;
    final account =
        (await tester.runAsync(() async {
          final account = await f.addAccount();
          await f.addCategory();
          return account;
        }))!;
    final model = TransactionViewModel(
      transactions: f.transactions,
      accounts: f.accounts,
      categories: f.categories,
      session: f.session,
      createTransactions: f.createTransactions,
      updateTransaction: f.updateTransaction,
    );
    addTearDown(model.dispose);

    await pumpForm(
      tester,
      ChangeNotifierProvider.value(
        value: model,
        child: const TransactionForm(),
      ),
    );
    for (var i = 0; i < 20 && !model.initForm.completed; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump();
    }
    await tester.pumpAndSettle();

    await tester.tap(find.text('Rent'));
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
            () => f.transactions.watchAll(f.userId).first,
          ))!.isNotEmpty,
    );
    await settleToast(tester);

    final txs =
        (await tester.runAsync(() => f.transactions.watchAll(f.userId).first))!;
    expect(txs, hasLength(1));
    expect(txs.single.amount, rs(200));
    expect(
      (await tester.runAsync(() => f.account(account.id)))!.balance,
      rs(800),
    );
  });

  for (final hasIncome in [true, false]) {
    testWidgets('income offers only income categories ($hasIncome)', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1600, 4000);
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);

      final f = (await tester.runAsync(Fixture.create))!;
      await tester.runAsync(() async {
        await f.addCategory();
        if (hasIncome) {
          await f.addCategory(name: 'Salary', type: CategoryType.credit);
        }
      });
      final model = TransactionViewModel(
        transactions: f.transactions,
        accounts: f.accounts,
        categories: f.categories,
        session: f.session,
        createTransactions: f.createTransactions,
        updateTransaction: f.updateTransaction,
      );
      addTearDown(model.dispose);
      await tester.pumpWidget(
        MaterialApp(
          home: ChangeNotifierProvider.value(
            value: model,
            child: const TransactionForm(income: true),
          ),
        ),
      );
      for (var i = 0; i < 20 && !model.initForm.completed; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 50)),
        );
        await tester.pump();
      }
      await tester.pumpAndSettle();

      expect(find.text('Rent'), findsNothing);
      expect(find.text('Salary'), hasIncome ? findsOneWidget : findsNothing);
      expect(
        find.text('No income categories yet'),
        hasIncome ? findsNothing : findsOneWidget,
      );
    });
  }
}
