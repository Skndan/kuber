import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kuber/features/transaction/domain/transaction_draft.dart';
import 'package:kuber/features/transaction/presentation/transaction_form.dart';
import 'package:kuber/features/transaction/presentation/transaction_viewmodel.dart';
import 'package:kuber/product/db/schema/transaction.schema.dart';
import 'package:provider/provider.dart';

import '../../support/fixture.dart';

void main() {
  testWidgets('editing keeps the optional fields', (tester) async {
    tester.view.physicalSize = const Size(1600, 4000);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);

    final f = (await tester.runAsync(Fixture.create))!;
    final Transaction tx =
        (await tester.runAsync(() async {
          final account = await f.addAccount();
          final category = await f.addCategory();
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

    expect(find.text('₹200'), findsOneWidget);
    expect(find.text('Landlord'), findsOneWidget);
    expect(find.text('January'), findsOneWidget);
  });
}
