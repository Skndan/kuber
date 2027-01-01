import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kuber/core/money/money.dart';
import 'package:kuber/features/onboarding/domain/money_check.dart';
import 'package:kuber/features/onboarding/domain/money_plan.dart';
import 'package:kuber/features/onboarding/domain/quiz_answers.dart';
import 'package:kuber/features/onboarding/presentation/plan_insights.dart';
import 'package:kuber/features/onboarding/presentation/steps/plan_step.dart';
import 'package:kuber/product/theme/material_theme.dart';

MoneyPlan _plan({
  Money? limit = const Money.rupees(40),
  Money? freed = const Money.rupees(900),
  Money? target = const Money.rupees(2000),
  MoneyArea? fixFirst = MoneyArea.planning,
  String? focusArea = 'Groceries',
}) => (
  monthlyBudget: const Money.rupees(8000),
  smallPerDayLimit: limit,
  freedPerMonth: freed,
  savingFor: SavingFor.trip,
  savingTarget: target,
  fixFirst: fixFirst,
  dailyTime: DailyTime.halfMinute,
  focusArea: focusArea,
  obstacle: Obstacle.forget,
);

Future<void> _pump(
  WidgetTester tester,
  MoneyPlan plan, {
  bool reduce = true,
  VoidCallback? onStart,
  Size size = const Size(360, 600),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: MaterialTheme().light(),
      home: MediaQuery(
        data: MediaQueryData(size: size, disableAnimations: reduce),
        child: Scaffold(body: PlanStep(plan: plan, onStart: onStart ?? () {})),
      ),
    ),
  );
  await tester.pump();
}

String _number(WidgetTester tester) =>
    tester.widget<Text>(find.byKey(const Key('big-number'))).data!;

String _limitBody(MoneyPlan plan) =>
    planInsights(plan).firstWhere((i) => i.label == 'Small payments').body;

void main() {
  testWidgets('opens on the budget, every chip, and the goal', (tester) async {
    await _pump(tester, _plan());
    expect(_number(tester), '₹8,000');
    for (final chip in [
      '₹2,000 for your trip',
      '₹40 a day',
      'Groceries',
      'Plan the month',
      'Reminder',
    ]) {
      expect(find.text(chip), findsOneWidget);
    }
    expect(find.text('Keep ₹2,000 a month'), findsOneWidget);
    expect(find.text("That's ₹24,000 in a year."), findsOneWidget);
    expect(find.text('👆 Tap a chip'), findsOneWidget);
    expect(tester.binding.transientCallbackCount, 0);
  });

  testWidgets('tapping a chip swaps the insight and hides the hint', (
    tester,
  ) async {
    await _pump(tester, _plan());
    await tester.tap(find.text('₹40 a day'));
    await tester.pumpAndSettle();
    expect(find.text('Stay under ₹40 a day'), findsOneWidget);
    expect(find.text('Keep ₹2,000 a month'), findsNothing);
    expect(find.text('👆 Tap a chip'), findsNothing);
  });

  testWidgets('the insight scrolls into view on a short screen', (
    tester,
  ) async {
    await _pump(tester, _plan(), size: const Size(360, 420));
    await tester.tap(find.text('₹40 a day'));
    await tester.pumpAndSettle();
    final body = find.text('That frees ₹900 of your ₹2,000 a month.');
    expect(
      tester.getBottomLeft(body).dy,
      lessThan(tester.getTopLeft(find.byType(FilledButton)).dy),
    );
  });

  testWidgets('the budget counts up, then the chips land', (tester) async {
    await _pump(tester, _plan(), reduce: false);
    final chip = find.text('Reminder');
    final high = tester.getCenter(chip).dy;
    expect(_number(tester), isNot('₹8,000'));
    await tester.pump(const Duration(milliseconds: 1100));
    expect(_number(tester), '₹8,000');
    await tester.pumpAndSettle();
    expect(tester.getCenter(chip).dy, greaterThan(high + 150));
  });

  testWidgets('tapping during the opening finishes it', (tester) async {
    await _pump(tester, _plan(), reduce: false);
    await tester.tap(find.text('to spend a month'));
    await tester.pump();
    expect(_number(tester), '₹8,000');
    await tester.pumpAndSettle();
  });

  testWidgets('the button starts the plan', (tester) async {
    var started = 0;
    await _pump(tester, _plan(), onStart: () => started++);
    await tester.tap(find.text('Start my plan'));
    expect(started, 1);
  });

  test('the daily limit says how much of the goal it covers', () {
    expect(_limitBody(_plan()), 'That frees ₹900 of your ₹2,000 a month.');
    expect(
      _limitBody(_plan(freed: const Money.rupees(2000))),
      'That frees ₹2,000 a month. Your goal is covered.',
    );
    expect(_limitBody(_plan(target: null)), 'That frees ₹900 a month.');
    expect(_limitBody(_plan(freed: null)), "That's about what you spend now.");
  });

  test('chips without an answer are left out', () {
    final labels = planInsights(
      _plan(limit: null, freed: null, focusArea: null),
    ).map((i) => i.label);
    expect(labels, ['Your goal', 'Fix first', 'Your habit']);
  });

  test('with nothing to fix, it does not say "Fix first"', () {
    final insights = planInsights(_plan(fixFirst: null));
    expect(insights.map((i) => i.label), isNot(contains('Fix first')));
    expect(insights.map((i) => i.title), contains('Your habits already work'));
  });
}
