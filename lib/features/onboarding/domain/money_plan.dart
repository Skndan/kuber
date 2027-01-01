import 'package:kuber/core/money/money.dart';
import 'package:kuber/features/onboarding/domain/money_check.dart';
import 'package:kuber/features/onboarding/domain/quiz_answers.dart';

typedef MoneyPlan =
    ({
      Money monthlyBudget,
      Money? smallPerDayLimit,
      Money? freedPerMonth,
      SavingFor? savingFor,
      Money? savingTarget,
      MoneyArea? fixFirst,
      DailyTime? dailyTime,
      String? focusArea,
      Obstacle? obstacle,
    });

/// Low end of an income range. "Under ₹15,000" uses ₹10,000.
Money incomeFromRange(String range) => switch (range) {
  'Under ₹15,000' => const Money.rupees(10000),
  '₹15,000–₹30,000' => const Money.rupees(15000),
  '₹30,000–₹50,000' => const Money.rupees(30000),
  '₹50,000–₹1,00,000' => const Money.rupees(50000),
  '₹1,00,000 or more' => const Money.rupees(100000),
  _ => const Money.rupees(20000),
};

Money personaBudget(String? persona) => switch (persona) {
  'Student' => const Money.rupees(8000),
  'Salaried' => const Money.rupees(30000),
  'Freelancer' => const Money.rupees(25000),
  'Business Owner' => const Money.rupees(50000),
  'Homemaker' => const Money.rupees(25000),
  'Retired' => const Money.rupees(20000),
  _ => const Money.rupees(20000),
};

/// A [monthly] amount scaled to one [period], to the nearest ₹10.
Money budgetForPeriod(Money monthly, String period) {
  final amount = switch (period) {
    'daily' => monthly ~/ 30,
    'weekly' => monthly * 7 ~/ 30,
    'yearly' => monthly * 12,
    _ => monthly,
  };
  return Money.rupees((amount.paise / 1000).round() * 10);
}

MoneyPlan buildMoneyPlan(QuizAnswers quiz, {String? persona}) {
  final daily = quiz.smallDaily;
  final income = quiz.incomeFrom;
  return (
    monthlyBudget: income == null ? personaBudget(persona) : (income * 4) ~/ 5,
    smallPerDayLimit:
        daily == null ? null : (daily * (10 - quiz.cutTenths)) ~/ 10,
    freedPerMonth:
        daily == null || quiz.cutTenths == 0
            ? null
            : (daily * 30 * quiz.cutTenths) ~/ 10,
    savingFor: quiz.savingFor,
    savingTarget: quiz.keepPerMonth ?? quiz.savingTarget,
    fixFirst: weakAreas(quiz).firstOrNull,
    dailyTime: quiz.dailyTime,
    focusArea: quiz.focusArea,
    obstacle: quiz.obstacle,
  );
}

Map<String, dynamic> moneyPlanToJson(MoneyPlan plan) => {
  'monthlyBudget': plan.monthlyBudget.paise,
  'smallPerDayLimit': plan.smallPerDayLimit?.paise,
  'freedPerMonth': plan.freedPerMonth?.paise,
  'savingFor': plan.savingFor?.name,
  'savingTarget': plan.savingTarget?.paise,
  'fixFirst': plan.fixFirst?.name,
  'dailyTime': plan.dailyTime?.name,
  'focusArea': plan.focusArea,
  'obstacle': plan.obstacle?.name,
};

MoneyPlan moneyPlanFromJson(Map<String, dynamic> json) {
  T? named<T extends Enum>(List<T> values, Object? name) {
    if (name is! String) return null;
    for (final value in values) {
      if (value.name == name) return value;
    }
    return null;
  }

  Money? money(Object? paise) => paise is int ? Money(paise) : null;

  return (
    monthlyBudget: money(json['monthlyBudget']) ?? Money.zero,
    smallPerDayLimit: money(json['smallPerDayLimit']),
    freedPerMonth: money(json['freedPerMonth']),
    savingFor: named(SavingFor.values, json['savingFor']),
    savingTarget: money(json['savingTarget']),
    fixFirst: named(MoneyArea.values, json['fixFirst']),
    dailyTime: named(DailyTime.values, json['dailyTime']),
    focusArea: json['focusArea'] as String?,
    obstacle: named(Obstacle.values, json['obstacle']),
  );
}
