import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kuber/core/money/money.dart';
import 'package:kuber/features/onboarding/domain/onboarding_draft.dart';
import 'package:kuber/features/onboarding/presentation/steps/budget_step.dart';
import 'package:kuber/features/onboarding/presentation/steps/first_expense_step.dart';
import 'package:kuber/features/onboarding/presentation/steps/name_step.dart';
import 'package:kuber/features/onboarding/presentation/steps/ready_step.dart';
import 'package:kuber/features/onboarding/presentation/steps/reminder_step.dart';
import 'package:kuber/features/profile/domain/reminder_content.dart';
import 'package:kuber/product/components/ui/keypad.dart';
import 'package:kuber/product/db/schema/category.schema.dart';
import 'package:kuber/product/theme/material_theme.dart';

final _example = NotificationModel().defaultNotification;

Widget _app(
  Widget child, {
  Size size = const Size(360, 800),
  double textScale = 1,
}) {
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
  testWidgets('the name field asks the keyboard for a given name', (
    tester,
  ) async {
    await tester.pumpWidget(_app(NameStep(name: '', onChanged: (_) {})));

    expect(find.text('How would you want us to call you?'), findsOneWidget);
    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.autofillHints, contains(AutofillHints.givenName));
    expect(field.keyboardType, TextInputType.name);
  });

  testWidgets('moving the budget slider updates the amount field', (
    tester,
  ) async {
    var amount = const Money.rupees(8000);
    await tester.pumpWidget(
      _app(
        StatefulBuilder(
          builder: (context, setState) {
            return BudgetStep(
              amount: amount,
              suggested: const Money.rupees(8000),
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

  testWidgets('first expense chips work before an amount is typed', (
    tester,
  ) async {
    FirstExpense? expense;
    final groceries =
        Category()
          ..name = 'Groceries'
          ..icon = '🛒';
    await tester.pumpWidget(
      _app(
        FirstExpenseStep(
          categories: [groceries],
          accounts: [DraftAccount(StarterAccount.cash)],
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
    expect(expense?.account, 'cash');
  });

  testWidgets('a custom reminder time shows as selected', (tester) async {
    await tester.pumpWidget(
      _app(
        ReminderStep(
          selected: (hour: 20, minute: 15),
          example: _example,
          onPick: (_) {},
        ),
      ),
    );

    expect(find.text('8:15 PM'), findsOneWidget);
    expect(find.text('🔔 Kuber · 8:15 PM'), findsOneWidget);
    expect(find.textContaining('allow notifications'), findsOneWidget);
  });

  testWidgets('setup steps fit 360dp and 200 percent text', (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      _app(NameStep(name: 'Balaji', onChanged: (_) {}), textScale: 2),
    );
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(
      _app(
        BudgetStep(
          amount: const Money.rupees(8000),
          suggested: const Money.rupees(8000),
          onChanged: (_) {},
        ),
        size: const Size(360, 800),
        textScale: 2,
      ),
    );
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(
      _app(
        ReminderStep(
          selected: (hour: 19, minute: 0),
          example: _example,
          onPick: (_) {},
        ),
        textScale: 2,
      ),
    );
    expect(tester.takeException(), isNull);

    final groceries =
        Category()
          ..name = 'Groceries'
          ..icon = '🛒';
    final expense = (
      amount: const Money.rupees(240),
      category: 'Groceries',
      account: 'cash',
      at: DateTime(2027),
    );
    await tester.pumpWidget(
      _app(
        FirstExpenseStep(
          categories: [groceries],
          accounts: [DraftAccount(StarterAccount.cash)],
          expense: expense,
          onChanged: (_) {},
        ),
        textScale: 2,
      ),
    );
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(
      _app(
        ReadyStep(
          budget: const Money.rupees(8000),
          expense: expense,
          dailyAverage: const Money.rupees(250),
          accountName: 'Cash',
          reminder: (hour: 19, minute: 0),
          categories: [groceries],
          onOpen: () {},
        ),
        textScale: 2,
      ),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('the budget page offers every period', (tester) async {
    String? picked;
    await tester.pumpWidget(
      _app(
        BudgetStep(
          amount: const Money.rupees(2100),
          suggested: const Money.rupees(2100),
          period: 'weekly',
          onPeriod: (value) => picked = value,
          onChanged: (_) {},
        ),
      ),
    );
    expect(find.text('Set your weekly budget'), findsOneWidget);
    expect(find.text('a week, about ₹300 a day'), findsOneWidget);
    await tester.tap(find.textContaining('Daily'));
    expect(picked, 'daily');
  });

  testWidgets('the budget page names itself and explains the amount', (
    tester,
  ) async {
    var amount = const Money.rupees(9000);
    await tester.pumpWidget(
      _app(
        StatefulBuilder(
          builder:
              (context, setState) => BudgetStep(
                amount: amount,
                suggested: const Money.rupees(9000),
                onChanged: (value) => setState(() => amount = value),
              ),
        ),
      ),
    );
    expect(find.text('Set your monthly budget'), findsOneWidget);
    expect(find.text('₹9,000'), findsOneWidget);
    expect(find.textContaining('about ₹300 a day'), findsOneWidget);
    expect(find.text('🎯 Right on your plan'), findsOneWidget);

    await tester.enterText(find.byType(TextField), '12000');
    await tester.pump();
    expect(find.textContaining('about ₹400 a day'), findsOneWidget);
    expect(find.text('🔥 ₹3,000 over your plan'), findsOneWidget);

    await tester.enterText(find.byType(TextField), '');
    await tester.pump();
    expect(amount, Money.zero);
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      isEmpty,
    );
  });

  testWidgets('a budget above the money entered shows a warning', (
    tester,
  ) async {
    Future<void> pump(Money? available) => tester.pumpWidget(
      _app(
        BudgetStep(
          amount: const Money.rupees(8000),
          suggested: const Money.rupees(8000),
          available: available,
          onChanged: (_) {},
        ),
      ),
    );
    const warning = '⚠️ More than you have now';

    await pump(const Money.rupees(5000));
    expect(find.text(warning), findsOneWidget);
    expect(find.textContaining('The other ₹3,000'), findsOneWidget);
    expect(find.textContaining('You can still continue.'), findsOneWidget);

    // Card dues can leave less than nothing.
    await pump(const Money.rupees(-1000));
    expect(find.text(warning), findsOneWidget);

    await pump(const Money.rupees(8000));
    expect(find.text(warning), findsNothing);
    await pump(null);
    expect(find.text(warning), findsNothing);
    expect(find.text('🎯 Right on your plan'), findsOneWidget);
  });

  testWidgets('the budget slider moves in steps of ₹500', (tester) async {
    final amounts = <Money>[];
    await tester.pumpWidget(
      _app(
        BudgetStep(
          amount: const Money.rupees(8000),
          suggested: const Money.rupees(8000),
          onChanged: amounts.add,
        ),
      ),
    );
    await tester.drag(find.byType(Slider), const Offset(63, 0));
    expect(amounts, isNotEmpty);
    expect(amounts.every((a) => a.paise % 50000 == 0), isTrue);
  });

  testWidgets('clearing the amount removes the first expense', (tester) async {
    FirstExpense? expense;
    final groceries =
        Category()
          ..name = 'Groceries'
          ..icon = '🛒';
    await tester.pumpWidget(
      _app(
        StatefulBuilder(
          builder:
              (context, setState) => FirstExpenseStep(
                categories: [groceries],
                accounts: [DraftAccount(StarterAccount.cash)],
                expense: expense,
                onChanged: (value) => setState(() => expense = value),
              ),
        ),
      ),
    );
    await tester.enterText(find.byType(TextField), '240');
    await tester.pump();
    expect(
      find.text('🛒 Groceries · ₹240 · Cash', skipOffstage: false),
      findsOneWidget,
    );

    await tester.enterText(find.byType(TextField), '');
    await tester.pump();
    expect(expense, isNull);
    expect(find.textContaining('₹240'), findsNothing);
  });

  testWidgets('the recap leaves out what was skipped', (tester) async {
    await tester.pumpWidget(
      _app(
        ReadyStep(
          budget: const Money.rupees(8000),
          expense: null,
          dailyAverage: const Money.rupees(258),
          accountName: null,
          reminder: null,
          categories: const [],
          onOpen: () {},
        ),
      ),
    );
    expect(find.text('Monthly budget'), findsOneWidget);
    expect(find.text('Daily reminder'), findsNothing);
    expect(find.text('₹258'), findsOneWidget);
  });

  testWidgets('the ready page celebrates, then settles on the real amounts', (
    tester,
  ) async {
    var opened = false;
    await tester.pumpWidget(
      MaterialApp(
        theme: MaterialTheme().light(),
        home: Scaffold(
          body: ReadyStep(
            budget: const Money.rupees(8000),
            expense: null,
            dailyAverage: const Money.rupees(258),
            accountName: null,
            reminder: null,
            categories: const [],
            onOpen: () => opened = true,
          ),
        ),
      ),
    );
    final confetti = find.byKey(const Key('confetti'));
    expect(confetti, findsOneWidget);
    expect(tester.getSize(confetti), tester.view.physicalSize / 3);
    expect(find.text('₹258'), findsNothing);

    // The confetti must not block the button.
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.text('Open Kuber'));
    expect(opened, isTrue);

    await tester.pump(const Duration(seconds: 2));
    expect(find.text('₹258'), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
    expect(confetti, findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the ready page has no confetti with reduced motion', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        ReadyStep(
          budget: null,
          expense: null,
          dailyAverage: null,
          accountName: null,
          reminder: null,
          categories: const [],
          onOpen: () {},
        ),
      ),
    );
    expect(find.byKey(const Key('confetti')), findsNothing);
    expect(find.text('--'), findsNWidgets(3));
  });
}
