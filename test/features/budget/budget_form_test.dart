import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kuber/features/budget/presentation/budget_form.dart';
import 'package:kuber/features/budget/presentation/budget_viewmodel.dart';
import 'package:provider/provider.dart';

import '../../support/fixture.dart';
import '../../support/form_app.dart';

void main() {
  Future<Fixture> openForm(WidgetTester tester) async {
    final f = (await tester.runAsync(Fixture.create))!;
    final model = BudgetViewModel(
      activeBudgets: f.activeBudgets,
      categories: f.categories,
      session: f.session,
      saveBudget: f.saveBudget,
      saveCategories: f.saveCategories,
    );
    addTearDown(model.dispose);
    await pumpForm(
      tester,
      ChangeNotifierProvider.value(value: model, child: const BudgetForm()),
    );
    return f;
  }

  testWidgets('an empty budget is not saved', (tester) async {
    final f = await openForm(tester);
    await tester.tap(find.widgetWithText(ElevatedButton, 'Create Budget'));
    await tester.pump();
    expect(await tester.runAsync(() => f.count(f.db.budgets)), 0);
    expect(find.text('Budget Title'), findsWidgets);
  });

  testWidgets('saving a budget stores the planned amount', (tester) async {
    final f = await openForm(tester);
    await tester.enterText(
      find.widgetWithText(TextField, 'Budget Title'),
      'Home',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Budget Amount'),
      '1000',
    );
    await tester.tap(find.widgetWithText(ElevatedButton, 'Create Budget'));
    await waitFor(
      tester,
      () async =>
          (await tester.runAsync(() => f.budgets.getTemplates(f.userId)))!
              .isNotEmpty,
    );
    await settleToast(tester);
    final templates =
        (await tester.runAsync(() => f.budgets.getTemplates(f.userId)))!;
    expect(templates, hasLength(1));
    expect(templates.single.title, 'Home');
    expect(templates.single.planned, rs(1000));
  });
}
