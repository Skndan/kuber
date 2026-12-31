typedef BudgetPeriod = ({DateTime start, DateTime end});

DateTime startOfDay(DateTime date) => DateTime(date.year, date.month, date.day);

/// Midnight at the start of the day after [date].
DateTime nextDay(DateTime date) =>
    DateTime(date.year, date.month, date.day + 1);

/// Calendar days from [from] through [to], counting both. Never below 1.
int daysLeft(DateTime from, DateTime to) {
  final days =
      DateTime.utc(
        to.year,
        to.month,
        to.day,
      ).difference(DateTime.utc(from.year, from.month, from.day)).inDays +
      1;
  return days < 1 ? 1 : days;
}

/// Keeps a month-cycle start day on a date every month has.
int clampMonthStartDay(int day) => day < 1 ? 1 : (day > 28 ? 28 : day);

/// The first cycle start strictly after [after].
DateTime nextMonthCycleStart(DateTime after, int monthStartDay) {
  final day = clampMonthStartDay(monthStartDay);
  final candidate = DateTime(after.year, after.month, day);
  if (candidate.isAfter(startOfDay(after))) return candidate;
  return DateTime(after.year, after.month + 1, day);
}

/// The date range of the [period] containing [date], or null if unknown.
BudgetPeriod? budgetPeriodRange(
  String period,
  DateTime date, {
  int monthStartDay = 1,
}) {
  final day = startOfDay(date);
  switch (period) {
    case 'daily':
      return (start: day, end: day);
    case 'weekly':
      final start = DateTime(day.year, day.month, day.day - (day.weekday - 1));
      return (
        start: start,
        end: DateTime(start.year, start.month, start.day + 6),
      );
    case 'monthly':
      final startDay = clampMonthStartDay(monthStartDay);
      final start =
          day.day >= startDay
              ? DateTime(day.year, day.month, startDay)
              : DateTime(day.year, day.month - 1, startDay);
      return (
        start: start,
        end: DateTime(start.year, start.month + 1, startDay - 1),
      );
    case 'yearly':
      return (start: DateTime(day.year, 1, 1), end: DateTime(day.year, 12, 31));
    default:
      return null;
  }
}
