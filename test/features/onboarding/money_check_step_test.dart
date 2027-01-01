import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kuber/features/onboarding/domain/month_story.dart';
import 'package:kuber/features/onboarding/domain/quiz_answers.dart';
import 'package:kuber/features/onboarding/presentation/steps/money_check_step.dart';
import 'package:kuber/features/onboarding/presentation/widgets/month_diagram.dart';
import 'package:kuber/product/theme/material_theme.dart';

import '../../support/fake_web_view.dart';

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
  testWidgets('shows the finding, the diagram, answers and the fix', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await _pump(tester, _tight());

    expect(
      find.bySemanticsLabel('Your money gets tight in the last week.'),
      findsOneWidget,
    );
    expect(find.text('You find out when it runs out.'), findsOneWidget);
    expect(find.byType(MonthDiagram), findsOneWidget);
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

  group('diagram', () {
    late FakeWebViewPlatform webView;

    setUp(() {
      InAppWebViewPlatform.instance = webView = FakeWebViewPlatform();
      rootBundle.clear();
    });

    Future<Map<String, dynamic>> drawn(
      WidgetTester tester,
      QuizAnswers quiz, {
      bool reduce = true,
    }) async {
      await _pump(tester, quiz, reduce: reduce);
      for (var i = 0; i < 20; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await tester.pump(const Duration(milliseconds: 10));
      }
      return webView.lastData;
    }

    List<num> line(Map<String, dynamic> data) => [
      for (final point in data['data'] as List) point['left'] as num,
    ];

    testWidgets('dips where the answers say and marks both moments', (
      tester,
    ) async {
      final data = await drawn(tester, _tight());
      final points = line(data);

      expect(points.first, greaterThan(0.7));
      expect(points[34], lessThan(0.2));
      expect(
        [for (final marker in data['markers'] as List) marker['category']],
        ['26', '34'],
      );
      expect(data['animate'], isFalse);
      expect(find.text('You find out here'), findsOneWidget);
      expect(find.text('With Kuber, you could see it here'), findsOneWidget);
    });

    testWidgets('a steady month stays level with no markers', (tester) async {
      final data = await drawn(tester, _onTop());
      expect(line(data), everyElement(greaterThan(0.6)));
      expect(data['markers'], isEmpty);
      expect(find.text('You notice here'), findsNothing);
    });

    testWidgets('the line falls only once the headline has landed', (
      tester,
    ) async {
      final before = await drawn(tester, _tight(), reduce: false);
      expect(line(before), everyElement(greaterThan(0.6)));
      expect(before['markers'], isEmpty);

      // A tap on the chart finishes the opening too.
      await tester.tap(find.byType(MonthDiagram));
      await tester.pump();
      expect(line(webView.lastData)[34], lessThan(0.2));
      expect(webView.lastData['animate'], isTrue);
      expect(webView.pages, hasLength(1));
    });
  });
}
