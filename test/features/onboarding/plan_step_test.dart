import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kuber/core/money/money.dart';
import 'package:kuber/features/onboarding/domain/money_check.dart';
import 'package:kuber/features/onboarding/domain/money_plan.dart';
import 'package:kuber/features/onboarding/domain/quiz_answers.dart';
import 'package:kuber/features/onboarding/presentation/steps/plan_step.dart';
import 'package:kuber/product/theme/material_theme.dart';

MoneyPlan _plan({required Money freed, required Money target}) => (
  monthlyBudget: const Money.rupees(8000),
  smallPerDayLimit: const Money.rupees(40),
  freedPerMonth: freed,
  savingFor: SavingFor.trip,
  savingTarget: target,
  fixFirst: MoneyArea.planning,
  dailyTime: DailyTime.halfMinute,
  focusArea: 'Groceries',
  obstacle: Obstacle.forget,
);

Future<void> _pump(WidgetTester tester, MoneyPlan plan) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: MaterialTheme().light(),
      home: MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: Scaffold(body: PlanStep(plan: plan, onStart: () {})),
      ),
    ),
  );
  await tester.pump();
}

void main() {
  testWidgets('the plan says spending less covers part of the target', (
    tester,
  ) async {
    await _pump(
      tester,
      _plan(freed: const Money.rupees(900), target: const Money.rupees(2000)),
    );
    expect(
      find.text('Spending less on small payments covers about ₹900 of it'),
      findsOneWidget,
    );
    expect(find.textContaining('one in five'), findsNothing);
  });

  testWidgets('the plan says spending less covers all of the target', (
    tester,
  ) async {
    await _pump(
      tester,
      _plan(freed: const Money.rupees(2000), target: const Money.rupees(2000)),
    );
    expect(
      find.text('Spending less on small payments covers all of it'),
      findsOneWidget,
    );
  });
}
