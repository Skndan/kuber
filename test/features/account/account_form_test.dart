import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kuber/features/account/presentation/account_form.dart';
import 'package:kuber/features/account/presentation/account_types.dart';
import 'package:kuber/features/account/presentation/account_viewmodel.dart';
import 'package:provider/provider.dart';

import '../../support/fixture.dart';
import '../../support/form_app.dart';

void main() {
  Future<Fixture> openForm(WidgetTester tester) async {
    final f = (await tester.runAsync(Fixture.create))!;
    final model = AccountViewModel(accounts: f.accounts, session: f.session);
    addTearDown(model.dispose);
    await pumpForm(
      tester,
      ChangeNotifierProvider.value(value: model, child: const AccountForm()),
    );
    return f;
  }

  testWidgets('an empty account is not saved', (tester) async {
    final f = await openForm(tester);
    await tester.tap(find.text('Save Account'));
    await tester.pump();
    expect(await tester.runAsync(() => f.accounts.getAll(f.userId)), isEmpty);
  });

  testWidgets('saving an account stores the balance', (tester) async {
    final f = await openForm(tester);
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
      '500',
    );
    await tester.tap(find.text('Save Account'));
    await waitFor(
      tester,
      () async =>
          (await tester.runAsync(() => f.accounts.getAll(f.userId)))!.isNotEmpty,
    );
    await settleToast(tester);
    final accounts = (await tester.runAsync(() => f.accounts.getAll(f.userId)))!;
    expect(accounts, hasLength(1));
    expect(accounts.single.name, 'Wallet');
    expect(accounts.single.balance, rs(500));
  });
}
