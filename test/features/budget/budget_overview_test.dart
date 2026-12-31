import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kuber/features/budget/presentation/budget_detail_view.dart';
import 'package:kuber/features/budget/presentation/period_items.dart';
import 'package:kuber/features/budget/presentation/widgets/budget_card.dart';

import '../../support/fixture.dart';

void main() {
  testWidgets('overview and card show spend outside the budget', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(2400, 3000);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);

    final f = (await tester.runAsync(Fixture.create))!;
    final details =
        (await tester.runAsync(() async {
          final rent = await f.addCategory();
          final food = await f.addCategory(name: 'Food');
          await f.addBudget(tracked: [rent]);
          await f.addRawTransaction(rent, 40);
          await f.addRawTransaction(food, 60);
          return f.activeBudget();
        }))!;

    await tester.pumpWidget(
      MaterialApp(
        home: BudgetCard(
          budget: details,
          period: periodList.firstWhere((p) => p.value == 'monthly'),
          onTap: () {},
          onAddCategory: () {},
        ),
      ),
    );
    expect(find.text('₹60.00 outside this budget'), findsOneWidget);

    await tester.pumpWidget(MaterialApp(home: BudgetDetail(budget: details)));
    await tester.pumpAndSettle();

    expect(find.text('₹40 spent'), findsOneWidget);
    expect(find.text('₹60 outside this budget'), findsOneWidget);

    await tester.tap(find.text('Categories'));
    await tester.pumpAndSettle();
    expect(find.text('Outside this budget'), findsOneWidget);
    expect(find.text('₹60 spent'), findsOneWidget);
  });
}
