import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kuber/core/money/money.dart';
import 'package:kuber/features/onboarding/domain/money_plan.dart';
import 'package:kuber/features/onboarding/domain/quiz_answers.dart';
import 'package:kuber/features/onboarding/presentation/steps/cost_step.dart';
import 'package:kuber/features/onboarding/presentation/widgets/wave_panel.dart';
import 'package:kuber/product/theme/material_theme.dart';

QuizAnswers _base() =>
    QuizAnswers()
      ..savingFor = SavingFor.trip
      ..savingTarget = const Money.rupees(2000)
      ..lastMonth = LastMonth.exact
      ..tightTime = TightTime.never
      ..tracking = TrackingHabit.notes
      ..smallPerDay = 0;

QuizAnswers _small() =>
    _base()
      ..smallPerDay = 3
      ..smallAmount = const Money.rupees(50);

Future<void> _pump(
  WidgetTester tester,
  QuizAnswers quiz, {
  bool reduce = true,
  ValueChanged<int>? onCut,
  ValueChanged<Money>? onKeep,
  VoidCallback? onChangeEnd,
}) async {
  tester.view.physicalSize = const Size(400, 800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: MaterialTheme().light(),
      home: MediaQuery(
        data: MediaQueryData(
          size: const Size(400, 800),
          disableAnimations: reduce,
        ),
        child: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) {
              return CostStep(
                quiz: quiz,
                plan: buildMoneyPlan(quiz),
                onCut: (tenths) {
                  onCut?.call(tenths);
                  setState(() => quiz.cutTenths = tenths);
                },
                onKeep: (amount) {
                  onKeep?.call(amount);
                  setState(() => quiz.keepPerMonth = amount);
                },
                onChangeEnd: onChangeEnd ?? () {},
              );
            },
          ),
        ),
      ),
    ),
  );
  await tester.pump();
}

Finder _counted(String text) => find.byWidgetPredicate(
  (widget) =>
      widget is Text &&
      widget.key == const Key('big-number') &&
      widget.data == text,
);

void main() {
  testWidgets('small payments open on a 20% cut and the trip bar', (
    tester,
  ) async {
    await _pump(tester, _small());
    expect(find.text('🪙 If you spend 20% less'), findsOneWidget);
    expect(_counted('₹43,800'), findsOneWidget);
    expect(find.text('a year on small payments.'), findsOneWidget);
    expect(find.text('💚 ₹900 a month back'), findsOneWidget);
    expect(find.text('Drag the wave'), findsOneWidget);
    expect(find.byKey(CostStep.dragArrowKey), findsOneWidget);
    expect(tester.getSize(find.byKey(CostStep.dragArrowKey)).height, 48);
    final handleY = tester.getCenter(find.byKey(WavePanel.handleKey)).dy;
    final arrowY = tester.getCenter(find.byKey(CostStep.dragArrowKey)).dy;
    final hintY = tester.getCenter(find.text('Drag the wave')).dy;
    final amountY = tester.getCenter(find.text('💚 ₹900 a month back')).dy;
    expect(arrowY, greaterThan(handleY));
    expect(hintY, greaterThan(arrowY));
    expect(hintY, lessThan(amountY));
    expect(find.text('✈️ Toward your trip'), findsOneWidget);
    expect(find.text('₹900 of ₹2,000 a month'), findsOneWidget);
    expect(find.text('12 tight patches a year'), findsNothing);
    expect(find.text('Log it. Kuber adds it up.'), findsNothing);
    expect(find.text('Skip one in five'), findsNothing);
  });

  testWidgets('the opening counts up, then the wave rises to 20%', (
    tester,
  ) async {
    await _pump(tester, _small(), reduce: false);
    expect(find.text('🪙 If nothing changes'), findsOneWidget);
    expect(_counted('₹54,750'), findsNothing);
    await tester.pump(const Duration(milliseconds: 1100));
    expect(_counted('₹54,750'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 1200));
    expect(find.text('🪙 If you spend 20% less'), findsOneWidget);
    expect(_counted('₹43,800'), findsOneWidget);
  });

  testWidgets('dragging up keeps more and fills more of the trip', (
    tester,
  ) async {
    var cut = 2;
    await _pump(tester, _small(), onCut: (value) => cut = value);
    await tester.drag(find.byKey(WavePanel.handleKey), const Offset(0, -220));
    await tester.pumpAndSettle();
    expect(cut, greaterThan(2));
    expect(find.textContaining('a month back'), findsOneWidget);
    expect(find.text('Drag the wave'), findsNothing);
    expect(find.byKey(CostStep.dragArrowKey), findsNothing);
  });

  testWidgets('dragging down to nothing brings back the full year', (
    tester,
  ) async {
    await _pump(tester, _small());
    await tester.drag(find.byKey(WavePanel.handleKey), const Offset(0, 280));
    await tester.pumpAndSettle();
    expect(find.text('🪙 If nothing changes'), findsOneWidget);
    expect(_counted('₹54,750'), findsOneWidget);
  });

  testWidgets('the trip bar says so when the target is fully covered', (
    tester,
  ) async {
    await _pump(tester, _small()..savingTarget = const Money.rupees(500));
    expect(find.text('All ₹500 a month covered'), findsOneWidget);
  });

  testWidgets('without small payments the year is the monthly amount', (
    tester,
  ) async {
    await _pump(tester, _base()..lastMonth = LastMonth.unknown);
    expect(find.text('✈️ In a year, you could have'), findsOneWidget);
    expect(_counted('₹24,000'), findsOneWidget);
    expect(find.text('for your trip.'), findsOneWidget);
    expect(find.text('Toward your trip'), findsNothing);
  });

  testWidgets('dragging without small payments changes the monthly amount', (
    tester,
  ) async {
    Money? kept;
    await _pump(tester, _base(), onKeep: (amount) => kept = amount);
    await tester.drag(find.byKey(WavePanel.handleKey), const Offset(0, -220));
    await tester.pumpAndSettle();
    expect(kept, isNotNull);
    expect(kept!.paise, greaterThan(const Money.rupees(2000).paise));
  });

  testWidgets('reduced motion shows the finished small-payments screen', (
    tester,
  ) async {
    await _pump(tester, _small());
    expect(_counted('₹43,800'), findsOneWidget);
    expect(tester.binding.transientCallbackCount, 0);
  });

  testWidgets('the handle can be moved with slider actions', (tester) async {
    final semantics = tester.ensureSemantics();
    var cut = 2;
    await _pump(tester, _small(), onCut: (value) => cut = value);
    final node = tester.getSemantics(find.byKey(WavePanel.handleKey));
    node.owner!.performAction(node.id, SemanticsAction.increase);
    await tester.pump();
    expect(cut, 3);
    semantics.dispose();
  });

  testWidgets('touching the handle finishes the opening', (tester) async {
    await _pump(tester, _small(), reduce: false);
    expect(_counted('₹54,750'), findsNothing);
    await tester.tap(find.byKey(WavePanel.handleKey));
    await tester.pump();
    expect(find.text('🪙 If you spend 20% less'), findsOneWidget);
    expect(_counted('₹43,800'), findsOneWidget);
  });
}
