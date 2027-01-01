import 'package:flutter_test/flutter_test.dart';
import 'package:kuber/core/money/money.dart';
import 'package:kuber/features/onboarding/domain/money_check.dart';
import 'package:kuber/features/onboarding/domain/money_plan.dart';
import 'package:kuber/features/onboarding/domain/month_story.dart';
import 'package:kuber/features/onboarding/domain/quiz_answers.dart';

QuizAnswers _dip({
  TightTime tight = TightTime.lastWeek,
  Overspend? overspend = Overspend.runsOut,
}) =>
    QuizAnswers()
      ..tightTime = tight
      ..overspend = overspend
      ..lastMonth = LastMonth.unknown
      ..budgeting = Budgeting.none
      ..places = Places.one
      ..triedBefore = TriedBefore.still;

QuizAnswers _steady({required bool weak}) {
  final quiz =
      QuizAnswers()
        ..tightTime = TightTime.never
        ..lastMonth = LastMonth.exact
        ..overspend = Overspend.rightAway
        ..places = Places.one
        ..triedBefore = TriedBefore.still;
  quiz.budgeting = weak ? Budgeting.none : Budgeting.written;
  return quiz;
}

void main() {
  test('missing answers draw a month with no claim and no markers', () {
    final story = buildMonthStory(QuizAnswers());
    expect(story.tight, isNull);
    expect(story.overspend, isNull);
    expect(story.dips, isFalse);
    expect(story.dipStartsAt, isNull);
    expect(story.lowAt, isNull);
    expect(story.findOutAt, isNull);
    expect(story.couldSeeAt, isNull);
    expect(story.fixFirst, isNull);
    expect(story.hasWeakAreas, isFalse);
    expect(story.facts, isEmpty);
  });

  test('each tight time sets the low point and starts the dip 0.2 earlier', () {
    expect(buildMonthStory(_dip(tight: TightTime.early)).lowAt, 0.3);
    expect(buildMonthStory(_dip(tight: TightTime.early)).dipStartsAt, 0.1);
    expect(buildMonthStory(_dip(tight: TightTime.midMonth)).lowAt, 0.55);
    expect(buildMonthStory(_dip(tight: TightTime.midMonth)).dipStartsAt, 0.35);
    expect(buildMonthStory(_dip(tight: TightTime.lastWeek)).lowAt, 0.85);
    expect(buildMonthStory(_dip(tight: TightTime.lastWeek)).dipStartsAt, 0.65);
  });

  test('never tight and a missing tight answer draw a level line', () {
    for (final tight in [TightTime.never, null]) {
      final story = buildMonthStory(
        QuizAnswers()
          ..tightTime = tight
          ..overspend = Overspend.runsOut,
      );
      expect(story.dips, isFalse);
      expect(story.dipStartsAt, isNull);
      expect(story.lowAt, isNull);
      expect(story.findOutAt, isNull);
      expect(story.couldSeeAt, isNull);
    }
  });

  test('each overspend answer places the markers on a dip', () {
    final rightAway = buildMonthStory(_dip(overspend: Overspend.rightAway));
    expect(rightAway.findOutAt, rightAway.dipStartsAt);
    expect(rightAway.couldSeeAt, isNull);

    final monthEnd = buildMonthStory(_dip(overspend: Overspend.monthEnd));
    expect(monthEnd.findOutAt, 1.0);
    expect(monthEnd.couldSeeAt, monthEnd.dipStartsAt);

    final runsOut = buildMonthStory(_dip(overspend: Overspend.runsOut));
    expect(runsOut.findOutAt, runsOut.lowAt);
    expect(runsOut.couldSeeAt, runsOut.dipStartsAt);

    final never = buildMonthStory(_dip(overspend: Overspend.never));
    expect(never.findOutAt, isNull);
    expect(never.couldSeeAt, never.dipStartsAt);

    final missing = buildMonthStory(_dip(overspend: null));
    expect(missing.findOutAt, isNull);
    expect(missing.couldSeeAt, isNull);
  });

  test('every tight and overspend pair keeps markers inside the month', () {
    for (final tight in [...TightTime.values, null]) {
      for (final overspend in [...Overspend.values, null]) {
        final story = buildMonthStory(
          _dip(tight: tight ?? TightTime.lastWeek)
            ..tightTime = tight
            ..overspend = overspend,
        );
        for (final at in [
          story.dipStartsAt,
          story.lowAt,
          story.findOutAt,
          story.couldSeeAt,
        ]) {
          if (at != null) {
            expect(at, inInclusiveRange(0, 1));
          }
        }
        if (story.dips) {
          expect(story.dipStartsAt, lessThan(story.lowAt!));
        }
      }
    }
  });

  test('fix first matches the plan and reports whether anything is weak', () {
    final quiz =
        QuizAnswers()
          ..lastMonth = LastMonth.exact
          ..budgeting = Budgeting.none
          ..overspend = Overspend.rightAway
          ..places = Places.one
          ..triedBefore = TriedBefore.quitInWeek;
    final story = buildMonthStory(quiz);
    expect(story.fixFirst, MoneyArea.planning);
    expect(story.fixFirst, buildMoneyPlan(quiz).fixFirst);
    expect(story.hasWeakAreas, isTrue);

    final strong = buildMonthStory(_steady(weak: false));
    expect(strong.fixFirst, isNull);
    expect(strong.hasWeakAreas, isFalse);
    expect(strong.fixFirst, buildMoneyPlan(_steady(weak: false)).fixFirst);
  });

  test('a steady month with a fix still names that fix', () {
    final story = buildMonthStory(_steady(weak: true));
    expect(story.dips, isFalse);
    expect(story.tight, TightTime.never);
    expect(story.hasWeakAreas, isTrue);
    expect(story.fixFirst, MoneyArea.planning);
  });

  test('facts start with the answer behind fix first, then small payments', () {
    final quiz =
        QuizAnswers()
          ..lastMonth = LastMonth.unknown
          ..budgeting = Budgeting.none
          ..overspend = Overspend.rightAway
          ..places = Places.one
          ..triedBefore = TriedBefore.still
          ..smallPerDay = 3
          ..smallAmount = const Money.rupees(50)
          ..tightTime = TightTime.never;
    expect(buildMonthStory(quiz).facts, [
      const MonthFact.area(MoneyArea.knowing, lastMonth: LastMonth.unknown),
      const MonthFact.smallPayments(3),
      const MonthFact.area(MoneyArea.planning, budgeting: Budgeting.none),
    ]);
  });

  test(
    'facts stay at three and skip the overspend answer a dip already says',
    () {
      final quiz =
          QuizAnswers()
            ..lastMonth = LastMonth.rough
            ..budgeting = Budgeting.rough
            ..overspend = Overspend.monthEnd
            ..places = Places.many
            ..triedBefore = TriedBefore.quitInWeek
            ..smallPerDay = 6
            ..smallAmount = const Money.rupees(20)
            ..tightTime = TightTime.lastWeek;
      expect(buildMonthStory(quiz).facts, [
        const MonthFact.area(MoneyArea.knowing, lastMonth: LastMonth.rough),
        const MonthFact.smallPayments(6),
        const MonthFact.area(MoneyArea.planning, budgeting: Budgeting.rough),
      ]);
    },
  );

  test(
    'a steady month keeps the overspend fact when the second line does not say it',
    () {
      final quiz =
          QuizAnswers()
            ..lastMonth = LastMonth.exact
            ..budgeting = Budgeting.written
            ..overspend = Overspend.never
            ..places = Places.one
            ..triedBefore = TriedBefore.still
            ..tightTime = TightTime.never;
      expect(buildMonthStory(quiz).facts, [
        const MonthFact.area(MoneyArea.early, overspend: Overspend.never),
      ]);
    },
  );

  test('a dip leaves out the overspend fact even when it is the first fix', () {
    final quiz =
        QuizAnswers()
          ..lastMonth = LastMonth.exact
          ..budgeting = Budgeting.written
          ..overspend = Overspend.runsOut
          ..places = Places.few
          ..triedBefore = TriedBefore.still
          ..tightTime = TightTime.midMonth;
    expect(buildMonthStory(quiz).fixFirst, MoneyArea.early);
    expect(buildMonthStory(quiz).facts, [
      const MonthFact.area(MoneyArea.oneView, places: Places.few),
    ]);
  });

  test('with nothing weak, facts are the strengths that are true', () {
    expect(buildMonthStory(_steady(weak: false)).facts, [
      const MonthFact.strength(MonthStrength.knowsLastMonth),
      const MonthFact.strength(MonthStrength.writtenBudget),
      const MonthFact.strength(MonthStrength.noticesRightAway),
    ]);
  });

  test(
    'a dip leaves out the overspend strength the second line already says',
    () {
      final quiz = _steady(weak: false)..tightTime = TightTime.lastWeek;
      expect(buildMonthStory(quiz).facts, [
        const MonthFact.strength(MonthStrength.knowsLastMonth),
        const MonthFact.strength(MonthStrength.writtenBudget),
      ]);
    },
  );

  test('small payments stay out when the count is none or missing', () {
    final none =
        QuizAnswers()
          ..lastMonth = LastMonth.unknown
          ..smallPerDay = 0
          ..tightTime = TightTime.never;
    expect(buildMonthStory(none).facts, [
      const MonthFact.area(MoneyArea.knowing, lastMonth: LastMonth.unknown),
    ]);

    final missing =
        QuizAnswers()
          ..lastMonth = LastMonth.unknown
          ..tightTime = TightTime.never;
    expect(buildMonthStory(missing).facts, [
      const MonthFact.area(MoneyArea.knowing, lastMonth: LastMonth.unknown),
    ]);
  });
}
