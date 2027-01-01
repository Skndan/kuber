import 'package:kuber/features/onboarding/domain/money_check.dart';
import 'package:kuber/features/onboarding/domain/quiz_answers.dart';

enum MonthStrength { knowsLastMonth, writtenBudget, noticesRightAway }

/// One answer shown under the month drawing. Wording lives in presentation.
class MonthFact {
  const MonthFact.area(
    this.area, {
    this.lastMonth,
    this.budgeting,
    this.overspend,
    this.places,
    this.triedBefore,
  }) : smallPerDay = null,
       strength = null;

  const MonthFact.smallPayments(this.smallPerDay)
    : area = null,
      lastMonth = null,
      budgeting = null,
      overspend = null,
      places = null,
      triedBefore = null,
      strength = null;

  const MonthFact.strength(this.strength)
    : area = null,
      lastMonth = null,
      budgeting = null,
      overspend = null,
      places = null,
      triedBefore = null,
      smallPerDay = null;

  final MoneyArea? area;
  final LastMonth? lastMonth;
  final Budgeting? budgeting;
  final Overspend? overspend;
  final Places? places;
  final TriedBefore? triedBefore;
  final int? smallPerDay;
  final MonthStrength? strength;

  @override
  bool operator ==(Object other) =>
      other is MonthFact &&
      other.area == area &&
      other.lastMonth == lastMonth &&
      other.budgeting == budgeting &&
      other.overspend == overspend &&
      other.places == places &&
      other.triedBefore == triedBefore &&
      other.smallPerDay == smallPerDay &&
      other.strength == strength;

  @override
  int get hashCode => Object.hash(
    area,
    lastMonth,
    budgeting,
    overspend,
    places,
    triedBefore,
    smallPerDay,
    strength,
  );
}

/// Positions are fractions of the month from 0 to 1.
class MonthStory {
  const MonthStory({
    required this.tight,
    required this.overspend,
    required this.dipStartsAt,
    required this.lowAt,
    required this.findOutAt,
    required this.couldSeeAt,
    required this.fixFirst,
    required this.hasWeakAreas,
    required this.facts,
  });

  final TightTime? tight;
  final Overspend? overspend;
  final double? dipStartsAt;
  final double? lowAt;
  final double? findOutAt;
  final double? couldSeeAt;
  final MoneyArea? fixFirst;
  final bool hasWeakAreas;
  final List<MonthFact> facts;

  bool get dips => lowAt != null;
}

MonthStory buildMonthStory(QuizAnswers quiz) {
  final weak = weakAreas(quiz);
  final (dipStartsAt, lowAt) = switch (quiz.tightTime) {
    TightTime.early => (0.1, 0.3),
    TightTime.midMonth => (0.35, 0.55),
    TightTime.lastWeek => (0.65, 0.85),
    TightTime.never || null => (null, null),
  };
  final dips = lowAt != null;
  final overspend = quiz.overspend;

  double? findOutAt;
  double? couldSeeAt;
  if (dips) {
    switch (overspend) {
      case Overspend.rightAway:
        findOutAt = dipStartsAt;
      case Overspend.monthEnd:
        findOutAt = 1;
        couldSeeAt = dipStartsAt;
      case Overspend.runsOut:
        findOutAt = lowAt;
        couldSeeAt = dipStartsAt;
      case Overspend.never:
        couldSeeAt = dipStartsAt;
      case null:
        break;
    }
  }

  return MonthStory(
    tight: quiz.tightTime,
    overspend: overspend,
    dipStartsAt: dipStartsAt,
    lowAt: lowAt,
    findOutAt: findOutAt,
    couldSeeAt: couldSeeAt,
    fixFirst: weak.firstOrNull,
    hasWeakAreas: weak.isNotEmpty,
    facts: _facts(quiz, weak, dips: dips),
  );
}

List<MonthFact> _facts(
  QuizAnswers quiz,
  List<MoneyArea> weak, {
  required bool dips,
}) {
  final omitOverspend = dips && quiz.overspend != null;
  if (weak.isEmpty) {
    return [
      if (quiz.lastMonth == LastMonth.exact)
        const MonthFact.strength(MonthStrength.knowsLastMonth),
      if (quiz.budgeting == Budgeting.written)
        const MonthFact.strength(MonthStrength.writtenBudget),
      if (quiz.overspend == Overspend.rightAway && !omitOverspend)
        const MonthFact.strength(MonthStrength.noticesRightAway),
    ];
  }

  final facts = <MonthFact>[];
  void addArea(MoneyArea area) {
    if (area == MoneyArea.early && omitOverspend) return;
    final fact = _areaFact(area, quiz);
    if (fact != null) facts.add(fact);
  }

  final fixFirst = weak.first;
  addArea(fixFirst);
  final small = quiz.smallPerDay;
  if (small != null && small > 0) {
    facts.add(MonthFact.smallPayments(small));
  }
  for (final area in MoneyArea.values) {
    if (area == fixFirst || !weak.contains(area)) continue;
    addArea(area);
  }
  return facts.take(3).toList();
}

MonthFact? _areaFact(MoneyArea area, QuizAnswers quiz) => switch (area) {
  MoneyArea.knowing when quiz.lastMonth != null => MonthFact.area(
    area,
    lastMonth: quiz.lastMonth,
  ),
  MoneyArea.planning when quiz.budgeting != null => MonthFact.area(
    area,
    budgeting: quiz.budgeting,
  ),
  MoneyArea.early when quiz.overspend != null => MonthFact.area(
    area,
    overspend: quiz.overspend,
  ),
  MoneyArea.oneView when quiz.places != null => MonthFact.area(
    area,
    places: quiz.places,
  ),
  MoneyArea.consistency when quiz.triedBefore != null => MonthFact.area(
    area,
    triedBefore: quiz.triedBefore,
  ),
  _ => null,
};
