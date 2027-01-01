import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kuber/features/onboarding/presentation/steps/cost_step.dart';
import 'package:kuber/features/onboarding/presentation/steps/name_step.dart';
import 'package:kuber/features/onboarding/presentation/steps/money_check_step.dart';
import 'package:kuber/features/onboarding/presentation/steps/plan_step.dart';
import 'package:kuber/features/onboarding/presentation/steps/question_step.dart';
import 'package:kuber/features/onboarding/presentation/steps/welcome_step.dart';
import 'package:kuber/features/onboarding/domain/money_check.dart';
import 'package:kuber/features/onboarding/domain/money_plan.dart';
import 'package:kuber/features/onboarding/domain/month_story.dart';
import 'package:kuber/features/onboarding/domain/quiz_answers.dart';
import 'package:kuber/product/theme/material_theme.dart';
import 'package:kuber/core/money/money.dart';

Widget _frame({
  required Widget child,
  required ThemeData theme,
  double textScale = 1,
}) {
  return MaterialApp(
    theme: theme,
    home: MediaQuery(
      data: MediaQueryData(
        size: const Size(360, 800),
        textScaler: TextScaler.linear(textScale),
        disableAnimations: true,
      ),
      child: Scaffold(body: child),
    ),
  );
}

void main() {
  final light = MaterialTheme().light();
  final dark = MaterialTheme().dark();

  for (final theme in [light, dark]) {
    for (final scale in [1.0, 2.0]) {
      testWidgets(
        'onboarding screens fit 360dp ${theme.brightness.name} ${scale}x text',
        (tester) async {
          tester.view.physicalSize = const Size(360, 800);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);

          Future<void> pump(Widget child) async {
            await tester.pumpWidget(
              _frame(child: child, theme: theme, textScale: scale),
            );
            await tester.pump();
            expect(tester.takeException(), isNull);
          }

          await pump(WelcomeStep(onStart: () {}));
          await pump(NameStep(name: 'Balaji', onChanged: (_) {}));
          await pump(
            QuestionStep(
              question: 'What best describes you?',
              options: const [('Student', '🎓'), ('Salaried', '💼')],
              selected: const {'Student'},
              multi: false,
              onSelect: (_) {},
            ),
          );
          await pump(
            QuestionStep(
              question: 'Where does your money usually go?',
              options: const [
                ('Food & Dining', '🍽️'),
                ('Groceries', '🛒'),
                ('Travel', '✈️'),
                ('Bills & Utilities', '💡'),
              ],
              selected: const {'Groceries'},
              multi: true,
              layout: QuestionLayout.stacked,
              onSelect: (_) {},
            ),
          );
          await pump(
            QuestionStep(
              question: 'About how much comes in each month?',
              options: const [('Under ₹15,000', ''), ('₹15,000–₹30,000', '')],
              selected: const {},
              multi: false,
              layout: QuestionLayout.numbers,
              onSelect: (_) {},
            ),
          );
          await pump(
            MoneyCheckStep(
              story: buildMonthStory(
                QuizAnswers()
                  ..tightTime = TightTime.lastWeek
                  ..overspend = Overspend.runsOut
                  ..lastMonth = LastMonth.unknown
                  ..budgeting = Budgeting.none
                  ..places = Places.one
                  ..triedBefore = TriedBefore.still
                  ..smallPerDay = 3
                  ..smallAmount = const Money.rupees(50),
              ),
            ),
          );
          await pump(
            MoneyCheckStep(
              story: buildMonthStory(
                QuizAnswers()
                  ..tightTime = TightTime.midMonth
                  ..overspend = Overspend.rightAway
                  ..lastMonth = LastMonth.exact
                  ..budgeting = Budgeting.written
                  ..places = Places.one
                  ..triedBefore = TriedBefore.still,
              ),
            ),
          );
          await pump(
            MoneyCheckStep(
              story: buildMonthStory(
                QuizAnswers()
                  ..tightTime = TightTime.never
                  ..overspend = Overspend.rightAway
                  ..lastMonth = LastMonth.exact
                  ..budgeting = Budgeting.none
                  ..places = Places.one
                  ..triedBefore = TriedBefore.still,
              ),
            ),
          );
          await pump(
            MoneyCheckStep(
              story: buildMonthStory(
                QuizAnswers()
                  ..tightTime = TightTime.never
                  ..overspend = Overspend.rightAway
                  ..lastMonth = LastMonth.exact
                  ..budgeting = Budgeting.written
                  ..places = Places.one
                  ..triedBefore = TriedBefore.still,
              ),
            ),
          );
          for (final quiz in [
            QuizAnswers()
              ..savingFor = SavingFor.trip
              ..savingTarget = const Money.rupees(2000)
              ..smallPerDay = 3
              ..smallAmount = const Money.rupees(50),
            QuizAnswers()
              ..savingFor = SavingFor.trip
              ..savingTarget = const Money.rupees(2000)
              ..smallPerDay = 3
              ..smallAmount = const Money.rupees(50)
              ..cutTenths = 0,
            QuizAnswers()
              ..savingFor = SavingFor.emergency
              ..savingTarget = const Money.rupees(500)
              ..smallPerDay = 6
              ..smallAmount = const Money.rupees(50)
              ..cutTenths = 5,
            QuizAnswers()
              ..savingFor = SavingFor.trip
              ..savingTarget = const Money.rupees(2000),
            QuizAnswers()
              ..savingFor = SavingFor.trip
              ..savingTarget = const Money.rupees(2000)
              ..keepPerMonth = const Money.rupees(10000),
          ]) {
            await pump(
              CostStep(
                quiz: quiz,
                plan: buildMoneyPlan(quiz),
                onCut: (_) {},
                onKeep: (_) {},
                onChangeEnd: () {},
              ),
            );
          }
          await pump(
            PlanStep(
              plan: (
                monthlyBudget: const Money.rupees(8000),
                smallPerDayLimit: const Money.rupees(40),
                freedPerMonth: const Money.rupees(300),
                savingFor: SavingFor.trip,
                savingTarget: const Money.rupees(2000),
                fixFirst: MoneyArea.planning,
                dailyTime: DailyTime.halfMinute,
                focusArea: 'Groceries',
                obstacle: Obstacle.forget,
              ),
              onStart: () {},
            ),
          );
        },
      );
    }
  }
}
