import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kuber/core/money/money.dart';
import 'package:kuber/product/components/motion/coin_burst.dart';
import 'package:kuber/product/components/motion/coin_fall.dart';
import 'package:kuber/product/components/motion/count_up_amount.dart';
import 'package:kuber/product/components/motion/journey_progress.dart';
import 'package:kuber/product/components/motion/money_check_reveal.dart';
import 'package:kuber/product/components/motion/plan_assembly.dart';
import 'package:kuber/product/components/motion/pressable_scale.dart';
import 'package:kuber/features/onboarding/presentation/steps/question_step.dart';
import 'package:kuber/product/components/motion/reduce_motion.dart';
import 'package:kuber/product/components/motion/step_transition.dart';

Widget _app(Widget child, {bool reduce = true}) {
  return MaterialApp(
    home: MediaQuery(
      data: MediaQueryData(
        disableAnimations: reduce,
        size: const Size(360, 640),
      ),
      child: Scaffold(body: child),
    ),
  );
}

Future<void> _dispose(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump();
  expect(tester.binding.transientCallbackCount, 0);
}

void main() {
  testWidgets('reduceMotion follows the system setting', (tester) async {
    late bool reduced;
    await tester.pumpWidget(
      _app(
        Builder(
          builder: (context) {
            reduced = reduceMotion(context);
            return const SizedBox();
          },
        ),
      ),
    );
    expect(reduced, isTrue);
  });

  testWidgets('PressableScale settles and disposes with reduced motion', (
    tester,
  ) async {
    var taps = 0;
    await tester.pumpWidget(
      _app(PressableScale(onTap: () => taps++, child: const Text('Pick'))),
    );
    await tester.pump();
    expect(find.text('Pick'), findsOneWidget);
    await tester.tap(find.text('Pick'));
    await tester.pump();
    expect(taps, 1);
    await _dispose(tester);
  });

  testWidgets('StepTransition shows the child with reduced motion', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(const StepTransition(forward: true, child: Text('Next step'))),
    );
    await tester.pump();
    expect(find.text('Next step'), findsOneWidget);
    await _dispose(tester);
  });

  testWidgets('CoinFall paints a still scene with reduced motion', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(const SizedBox(height: 180, child: CoinFall(scene: CoinScene.slip))),
    );
    await tester.pump();
    expect(find.byType(CoinFall), findsOneWidget);
    await _dispose(tester);
  });

  testWidgets('CountUpAmount shows the final totals with reduced motion', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        const CountUpAmount(
          monthly: Money.rupees(9000),
          yearly: Money.rupees(109500),
        ),
      ),
    );
    await tester.pump();
    expect(find.textContaining('9,000'), findsOneWidget);
    expect(find.textContaining('1,09,500'), findsOneWidget);
    await _dispose(tester);
  });

  testWidgets('CountUpAmount shows each total once while counting up', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        const CountUpAmount(
          monthly: Money.rupees(9000),
          yearly: Money.rupees(109500),
        ),
        reduce: false,
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 900));
    expect(find.text('₹9,000'), findsOneWidget);
    expect(find.text('₹1,09,500'), findsOneWidget);
    await _dispose(tester);
  });

  testWidgets('PlanAssembly shows the finished card with reduced motion', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        const PlanAssembly(
          lines: ['Keep ₹2,000 a month', 'Stay under ₹240 a day'],
          child: Text('Your plan'),
        ),
      ),
    );
    await tester.pump();
    expect(find.text('Your plan'), findsOneWidget);
    await _dispose(tester);
  });

  testWidgets('CoinBurst plays once and disposes with reduced motion', (
    tester,
  ) async {
    await tester.pumpWidget(_app(const CoinBurst()));
    await tester.pump();
    expect(find.byType(CoinBurst), findsOneWidget);
    await _dispose(tester);
  });

  testWidgets('JourneyProgress shows the chapter with reduced motion', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(const JourneyProgress(chapter: 1, progress: 0.5)),
    );
    await tester.pump();
    expect(find.text('Tracking'), findsOneWidget);
    await _dispose(tester);
  });

  testWidgets('MoneyCheckReveal shows every area with reduced motion', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        const MoneyCheckReveal(
          areas: [
            (title: 'Knowing', weak: true),
            (title: 'Planning', weak: false),
          ],
        ),
      ),
    );
    await tester.pump();
    expect(find.text('Knowing'), findsOneWidget);
    expect(find.text('Planning'), findsOneWidget);
    expect(find.text('Needs work'), findsOneWidget);
    expect(find.text('Strong'), findsOneWidget);
    await _dispose(tester);
  });

  testWidgets('StepTransition does not replay when the child rebuilds', (
    tester,
  ) async {
    Widget host(String label) => _app(
      StepTransition(
        key: const ValueKey('step'),
        forward: true,
        child: Text(label),
      ),
      reduce: false,
    );

    await tester.pumpWidget(host('Goals'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(tester.widget<Opacity>(find.byType(Opacity)).opacity, 1);

    await tester.pumpWidget(host('Goals selected'));
    await tester.pump();
    expect(tester.widget<Opacity>(find.byType(Opacity)).opacity, 1);
    await _dispose(tester);
  });

  testWidgets('multi-select keeps options in place after a tap', (
    tester,
  ) async {
    var selected = <String>{};
    await tester.pumpWidget(
      _app(
        SizedBox(
          height: 480,
          child: StatefulBuilder(
            builder: (context, setState) {
              return QuestionStep(
                question: 'What do you want from Kuber?',
                options: const [('Track spending', '📊'), ('Save goals', '🐷')],
                selected: selected,
                multi: true,
                onSelect: (label) {
                  setState(() {
                    selected = {...selected, label};
                  });
                },
              );
            },
          ),
        ),
        reduce: false,
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.text('Track spending'));
    await tester.pump();
    for (final fade in tester.widgetList<FadeTransition>(
      find.byType(FadeTransition),
    )) {
      expect(fade.opacity.value, 1);
    }
    expect(find.text('Track spending'), findsOneWidget);
    expect(find.text('Save goals'), findsOneWidget);
    await _dispose(tester);
  });

  testWidgets('PressableScale reports the tap without waiting for the bounce', (
    tester,
  ) async {
    var taps = 0;
    await tester.pumpWidget(
      _app(
        PressableScale(onTap: () => taps++, child: const Text('Pick')),
        reduce: false,
      ),
    );
    await tester.tap(find.text('Pick'));
    await tester.pump();
    expect(taps, 1);
    await tester.pump(const Duration(milliseconds: 300));
    await _dispose(tester);
  });

  testWidgets('looping CoinFall stops after disposal', (tester) async {
    await tester.pumpWidget(
      _app(
        const SizedBox(height: 180, child: CoinFall(scene: CoinScene.drain)),
        reduce: false,
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    await _dispose(tester);
  });
}
