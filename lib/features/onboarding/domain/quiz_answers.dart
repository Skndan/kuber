import 'package:kuber/core/money/money.dart';

enum TrackingHabit { none, memory, bankSms, notes, otherApp }

enum LastMonth { exact, rough, unknown }

enum TightTime { never, lastWeek, midMonth, early }

enum Obstacle { forget, typing, interest, avoidance }

enum SavingFor { emergency, trip, debt, purchase, family }

enum TriedBefore { never, quitInWeek, quitInMonths, still }

enum PaymentHabit { upi, cash, card, mix }

enum Places { one, two, three, few, many }

enum Budgeting { none, rough, written }

enum Overspend { rightAway, monthEnd, runsOut, never }

enum DailyTime { halfMinute, oneMinute, fiveMinutes }

/// Fields are null only until the question is answered.
class QuizAnswers {
  SavingFor? savingFor;
  Money? savingTarget;
  TriedBefore? triedBefore;
  PaymentHabit? payment;
  Places? places;
  Budgeting? budgeting;
  Overspend? overspend;
  DailyTime? dailyTime;
  TrackingHabit? tracking;
  LastMonth? lastMonth;
  TightTime? tightTime;
  int? smallPerDay; // 0, 1, 3 or 6: the low end, so we never overstate
  Money? smallAmount;
  int cutTenths = 2; // 0 to 5: tenths of small payments to spend less
  Money? keepPerMonth; // set only after the user drags a monthly amount
  Obstacle? obstacle;
  String? focusArea;
  Money? incomeFrom; // low end of the range; null when not shared
  bool incomeAnswered = false; // true for "Prefer not to say" too

  Money? get smallDaily => switch ((smallPerDay, smallAmount)) {
    (final count?, final amount?) when count > 0 => amount * count,
    _ => null,
  };
  Money? get smallPerMonth => smallDaily == null ? null : smallDaily! * 30;
  Money? get smallPerYear => smallDaily == null ? null : smallDaily! * 365;

  Map<String, dynamic> toJson() => {
    'savingFor': savingFor?.name,
    'savingTarget': savingTarget?.paise,
    'triedBefore': triedBefore?.name,
    'payment': payment?.name,
    'places': places?.name,
    'budgeting': budgeting?.name,
    'overspend': overspend?.name,
    'dailyTime': dailyTime?.name,
    'tracking': tracking?.name,
    'lastMonth': lastMonth?.name,
    'tightTime': tightTime?.name,
    'smallPerDay': smallPerDay,
    'smallAmount': smallAmount?.paise,
    'cutTenths': cutTenths,
    'keepPerMonth': keepPerMonth?.paise,
    'obstacle': obstacle?.name,
    'focusArea': focusArea,
    'incomeFrom': incomeFrom?.paise,
    'incomeAnswered': incomeAnswered,
  };

  static QuizAnswers fromJson(Map<String, dynamic>? json) {
    final quiz = QuizAnswers();
    if (json == null) return quiz;
    T? named<T extends Enum>(List<T> values, Object? name) {
      if (name is! String) return null;
      for (final value in values) {
        if (value.name == name) return value;
      }
      return null;
    }

    quiz
      ..savingFor = named(SavingFor.values, json['savingFor'])
      ..savingTarget =
          json['savingTarget'] is int
              ? Money(json['savingTarget'] as int)
              : null
      ..triedBefore = named(TriedBefore.values, json['triedBefore'])
      ..payment = named(PaymentHabit.values, json['payment'])
      ..places = named(Places.values, json['places'])
      ..budgeting = named(Budgeting.values, json['budgeting'])
      ..overspend = named(Overspend.values, json['overspend'])
      ..dailyTime = named(DailyTime.values, json['dailyTime'])
      ..tracking = named(TrackingHabit.values, json['tracking'])
      ..lastMonth = named(LastMonth.values, json['lastMonth'])
      ..tightTime = named(TightTime.values, json['tightTime'])
      ..smallPerDay = json['smallPerDay'] as int?
      ..smallAmount =
          json['smallAmount'] is int ? Money(json['smallAmount'] as int) : null
      ..cutTenths =
          json['cutTenths'] is int ? (json['cutTenths'] as int).clamp(0, 5) : 2
      ..keepPerMonth =
          json['keepPerMonth'] is int
              ? Money(json['keepPerMonth'] as int)
              : null
      ..obstacle = named(Obstacle.values, json['obstacle'])
      ..focusArea = json['focusArea'] as String?
      ..incomeFrom =
          json['incomeFrom'] is int ? Money(json['incomeFrom'] as int) : null
      ..incomeAnswered = json['incomeAnswered'] == true;
    return quiz;
  }
}
