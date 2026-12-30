typedef BudgetPeriod = ({DateTime start, DateTime end});

DateTime startOfDay(DateTime date) => DateTime(date.year, date.month, date.day);

/// The date range of the [period] containing [date], or null if unknown.
BudgetPeriod? budgetPeriodRange(String period, DateTime date) {
  final day = startOfDay(date);
  switch (period) {
    case 'daily':
      return (start: day, end: day);
    case 'weekly':
      final start = day.subtract(Duration(days: day.weekday - 1));
      return (start: start, end: start.add(const Duration(days: 6)));
    case 'monthly':
      return (
        start: DateTime(day.year, day.month, 1),
        end: DateTime(day.year, day.month + 1, 0),
      );
    case 'yearly':
      return (start: DateTime(day.year, 1, 1), end: DateTime(day.year, 12, 31));
    default:
      return null;
  }
}
