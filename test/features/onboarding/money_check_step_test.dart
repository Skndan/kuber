import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kuber/features/onboarding/domain/month_story.dart';
import 'package:kuber/features/onboarding/domain/quiz_answers.dart';
import 'package:kuber/features/onboarding/presentation/steps/money_check_step.dart';
import 'package:kuber/features/onboarding/presentation/widgets/month_diagram_slot.dart';
import 'package:kuber/product/theme/material_theme.dart';

QuizAnswers _tight() =>
    QuizAnswers()
      ..tightTime = TightTime.lastWeek
      ..overspend = Overspend.runsOut
      ..lastMonth = LastMonth.unknown
      ..budgeting = Budgeting.none
      ..places = Places.one
      ..triedBefore = TriedBefore.still;

QuizAnswers _onTop() =>
    QuizAnswers()
      ..tightTime = TightTime.never
      ..overspend = Overspend.rightAway
      ..lastMonth = LastMonth.exact
      ..budgeting = Budgeting.written
      ..places = Places.one
      ..triedBefore = TriedBefore.still;

Future<void> _pump(
  WidgetTester tester,
  QuizAnswers quiz, {
  bool reduce = true,
}) async {
  tester.view.physicalSize = const Size(400, 1400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: MaterialTheme().light(),
      home: MediaQuery(
        data: MediaQueryData(
          size: const Size(400, 1400),
          disableAnimations: reduce,
        ),
        child: Scaffold(body: MoneyCheckStep(story: buildMonthStory(quiz))),
      ),
    ),
  );
  await tester.pump();
}

void main() {
  testWidgets('shows the finding, the diagram slot, answers and the fix', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await _pump(tester, _tight());

    expect(
      find.bySemanticsLabel('Your money gets tight in the last week.'),
      findsOneWidget,
    );
    expect(find.text('You find out when it runs out.'), findsOneWidget);
    expect(find.byType(MonthDiagramSlot), findsOneWidget);
    expect(find.text('No idea what last month cost'), findsOneWidget);
    expect(find.text('No monthly budget'), findsOneWidget);
    expect(find.text('Fix first'), findsOneWidget);
    expect(find.text('Knowing where it went'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('nothing to fix hides Fix first and shows strengths', (
    tester,
  ) async {
    await _pump(tester, _onTop());
    expect(find.text('Fix first'), findsNothing);
    expect(find.text('You have a written budget'), findsOneWidget);
  });

  testWidgets('reduced motion shows the final state with nothing running', (
    tester,
  ) async {
    await _pump(tester, _tight());
    expect(tester.binding.transientCallbackCount, 0);
  });

  testWidgets('a tap finishes the reveal and it disposes cleanly', (
    tester,
  ) async {
    await _pump(tester, _tight(), reduce: false);
    expect(tester.binding.transientCallbackCount, greaterThan(0));
    await tester.tap(find.byType(MoneyCheckStep));
    await tester.pump();
    expect(tester.binding.transientCallbackCount, 0);

    await tester.pumpWidget(const SizedBox.shrink());
    expect(tester.binding.transientCallbackCount, 0);
  });
}
