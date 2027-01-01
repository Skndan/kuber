import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kuber/features/home/domain/get_budget_summary_use_case.dart';
import 'package:kuber/features/home/presentation/home_view.dart';
import 'package:kuber/features/home/presentation/home_viewmodel.dart';
import 'package:kuber/product/db/schema/category.schema.dart';
import 'package:provider/provider.dart';
import 'package:toastification/toastification.dart';

import '../../support/fixture.dart';

void main() {
  testWidgets('home loads the budget card without errors', (tester) async {
    tester.view.physicalSize = const Size(2400, 3000);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);

    final f = (await tester.runAsync(Fixture.create))!;
    await tester.runAsync(f.addBudget);
    final model = HomeViewModel(
      accounts: f.accounts,
      budgets: f.budgets,
      transactions: f.transactions,
      users: f.users,
      session: f.session,
      getBudgetSummary: GetBudgetSummaryUseCase(
        activeBudgets: f.activeBudgets,
        transactions: f.transactions,
        session: f.session,
      ),
    );
    addTearDown(model.dispose);

    await tester.pumpWidget(
      ToastificationWrapper(
        child: MaterialApp(
          home: ChangeNotifierProvider.value(
            value: model,
            child: HomeView(onTap: () {}),
          ),
        ),
      ),
    );
    for (var i = 0; i < 20 && !model.loadSummary.completed; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump();
    }
    // The summary can finish loading during the first frame.
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.text('Your Budget'), findsOneWidget);
    expect(model.summary, isNotNull);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('home explains spend outside the budget', (tester) async {
    tester.view.physicalSize = const Size(2400, 3000);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);

    final f = (await tester.runAsync(Fixture.create))!;
    await tester.runAsync(() async {
      final rent = await f.addCategory();
      final food = await f.addCategory(name: 'Food');
      await f.addBudget(tracked: [rent]);
      final now = DateTime.now();
      await f.addRawTransaction(rent, 40, at: now);
      await f.addRawTransaction(food, 60, at: now);
    });
    final model = HomeViewModel(
      accounts: f.accounts,
      budgets: f.budgets,
      transactions: f.transactions,
      users: f.users,
      session: f.session,
      getBudgetSummary: GetBudgetSummaryUseCase(
        activeBudgets: f.activeBudgets,
        transactions: f.transactions,
        session: f.session,
      ),
    );
    addTearDown(model.dispose);

    await tester.pumpWidget(
      ToastificationWrapper(
        child: MaterialApp(
          home: ChangeNotifierProvider.value(
            value: model,
            child: HomeView(onTap: () {}),
          ),
        ),
      ),
    );
    for (var i = 0; i < 20 && !model.loadSummary.completed; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump();
    }
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(
      find.text('₹40.00 counts toward budget · ₹60.00 outside budget'),
      findsOneWidget,
    );
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('home lists an expense once, above the month', (tester) async {
    tester.view.physicalSize = const Size(2400, 4000);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);

    final f = (await tester.runAsync(Fixture.create))!;
    await tester.runAsync(() async {
      await f.addBudget();
      final food = await f.addCategory(name: 'Food');
      await f.addRawTransaction(food, 60, at: DateTime.now());
    });
    final model = HomeViewModel(
      accounts: f.accounts,
      budgets: f.budgets,
      transactions: f.transactions,
      users: f.users,
      session: f.session,
      getBudgetSummary: GetBudgetSummaryUseCase(
        activeBudgets: f.activeBudgets,
        transactions: f.transactions,
        session: f.session,
      ),
    );
    addTearDown(model.dispose);

    await tester.pumpWidget(
      ToastificationWrapper(
        child: MaterialApp(
          home: ChangeNotifierProvider.value(
            value: model,
            child: HomeView(onTap: () {}),
          ),
        ),
      ),
    );
    for (var i = 0; i < 20 && model.transactionList.isEmpty; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump();
    }
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 3));

    expect(tester.takeException(), isNull);
    expect(find.widgetWithText(ListTile, 'Food'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('Recent transactions')).dy,
      lessThan(tester.getTopLeft(find.text('This month')).dy),
    );
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('home without a budget shows no error toast', (tester) async {
    tester.view.physicalSize = const Size(2400, 3000);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);

    final f = (await tester.runAsync(Fixture.create))!;
    final model = HomeViewModel(
      accounts: f.accounts,
      budgets: f.budgets,
      transactions: f.transactions,
      users: f.users,
      session: f.session,
      getBudgetSummary: GetBudgetSummaryUseCase(
        activeBudgets: f.activeBudgets,
        transactions: f.transactions,
        session: f.session,
      ),
    );
    addTearDown(model.dispose);

    await tester.pumpWidget(
      ToastificationWrapper(
        child: MaterialApp(
          home: ChangeNotifierProvider.value(
            value: model,
            child: HomeView(onTap: () {}),
          ),
        ),
      ),
    );
    for (var i = 0; i < 20 && !model.loadSummary.completed; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump();
    }
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.text('Set a monthly budget'), findsOneWidget);
    expect(find.textContaining('No budget found'), findsNothing);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('home shows each section once it has data', (tester) async {
    tester.view.physicalSize = const Size(2400, 8000);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);

    final f = (await tester.runAsync(Fixture.create))!;
    await tester.runAsync(() async {
      await f.addAccount();
      final food = await f.addCategory(name: 'Food');
      final funds = await f.addCategory(
        name: 'Funds',
        type: CategoryType.investment,
      );
      final pay = await f.addCategory(name: 'Pay', type: CategoryType.credit);
      await f.addBudget(planned: 100, tracked: [food]);
      final now = DateTime.now();
      await f.addRawTransaction(food, 90, at: now);
      await f.addRawTransaction(funds, 30, at: now);
      await f.addRawTransaction(pay, 500, at: now);
    });
    final model = HomeViewModel(
      accounts: f.accounts,
      budgets: f.budgets,
      transactions: f.transactions,
      users: f.users,
      session: f.session,
      getBudgetSummary: GetBudgetSummaryUseCase(
        activeBudgets: f.activeBudgets,
        transactions: f.transactions,
        session: f.session,
      ),
      activeBudgets: f.activeBudgets,
    );
    addTearDown(model.dispose);

    await tester.pumpWidget(
      ToastificationWrapper(
        child: MaterialApp(
          home: ChangeNotifierProvider.value(
            value: model,
            child: HomeView(onTap: () {}),
          ),
        ),
      ),
    );
    for (var i = 0; i < 10; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump();
    }
    await tester.pump(const Duration(seconds: 3));

    expect(tester.takeException(), isNull);
    final titles = [
      'Expense',
      'Limits to watch',
      'Recent transactions',
      'Money you have',
      'Last 7 days',
      'This month',
      'In and out this month',
      'Set aside this month',
    ];
    final tops = [for (final t in titles) tester.getTopLeft(find.text(t)).dy];
    expect(tops, [...tops]..sort());
    expect(find.text('₹10 left'), findsOneWidget);
    expect(find.text('💚 ₹410 left after spending'), findsOneWidget);
    expect(find.text('Where you paid'), findsNothing);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  });
}
