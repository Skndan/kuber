import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kuber/core/money/money.dart';
import 'package:kuber/features/onboarding/domain/onboarding_draft.dart';
import 'package:kuber/features/onboarding/presentation/steps/budget_step.dart';
import 'package:kuber/features/onboarding/presentation/steps/first_expense_step.dart';
import 'package:kuber/features/onboarding/presentation/steps/reminder_step.dart';
import 'package:kuber/product/components/ui/keypad.dart';
import 'package:kuber/product/db/schema/category.schema.dart';
import 'package:kuber/product/theme/material_theme.dart';

Widget _app(Widget child, {Size size = const Size(360, 800), double textScale = 1}) {
  return MaterialApp(
    theme: MaterialTheme().light(),
    home: MediaQuery(
      data: MediaQueryData(
        size: size,
        textScaler: TextScaler.linear(textScale),
        disableAnimations: true,
      ),
      child: Scaffold(body: KeypadHost(child: child)),
    ),
  );
}

void main() {
  testWidgets('moving the budget slider updates the amount field', (tester) async {
    var amount = const Money.rupees(8000);
    await tester.pumpWidget(
      _app(
        StatefulBuilder(
          builder: (context, setState) {
            return BudgetStep(
              amount: amount,
              onChanged: (value) => setState(() => amount = value),
            );
          },
        ),
      ),
    );

    await tester.drag(find.byType(Slider), const Offset(80, 0));
    await tester.pump();
    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.controller!.text, isNot('8000'));
    expect(Money.tryParse(field.controller!.text), amount);
  });

  testWidgets('first expense chips work before an amount is typed', (tester) async {
    FirstExpense? expense;
    final groceries =
        Category()
          ..name = 'Groceries'
          ..icon = '🛒';
    await tester.pumpWidget(
      _app(
        FirstExpenseStep(
          categories: [groceries],
          accounts: const [StarterAccount.cash],
          expense: expense,
          onChanged: (value) => expense = value,
        ),
      ),
    );

    await tester.tap(find.text('Groceries'));
    await tester.pump();
    await tester.tap(find.text('Cash'));
    await tester.pump();
    expect(find.text('cash'), findsNothing);
    expect(expense, isNull);

    await tester.enterText(find.byType(TextField), '240');
    await tester.pump();
    expect(expense?.amount, const Money.rupees(240));
    expect(expense?.category, 'Groceries');
    expect(expense?.account, StarterAccount.cash);
  });

  testWidgets('a custom reminder time shows as selected', (tester) async {
    await tester.pumpWidget(
      _app(
        ReminderStep(
          selected: (hour: 20, minute: 15),
          onPick: (_) {},
        ),
      ),
    );

    expect(find.text('Custom'), findsNothing);
    expect(find.text('8:15 PM'), findsOneWidget);
  });

  testWidgets('setup steps fit 360dp and 200 percent text', (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      _app(
        BudgetStep(amount: const Money.rupees(8000), onChanged: (_) {}),
        size: const Size(360, 800),
        textScale: 2,
      ),
    );
    expect(tester.takeException(), isNull);
  });
}
