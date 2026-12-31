import 'package:flutter_test/flutter_test.dart';
import 'package:kuber/features/budget/domain/budget_period.dart';

void main() {
  final date = DateTime(2026, 12, 30, 19, 30); // Wednesday

  test('daily covers one day', () {
    expect(budgetPeriodRange('daily', date), (
      start: DateTime(2026, 12, 30),
      end: DateTime(2026, 12, 30),
    ));
  });

  test('weekly runs Monday to Sunday', () {
    expect(budgetPeriodRange('weekly', date), (
      start: DateTime(2026, 12, 28),
      end: DateTime(2027, 1, 3),
    ));
  });

  test('monthly covers the calendar month', () {
    expect(budgetPeriodRange('monthly', date), (
      start: DateTime(2026, 12, 1),
      end: DateTime(2026, 12, 31),
    ));
  });

  test('yearly covers the calendar year', () {
    expect(budgetPeriodRange('yearly', date), (
      start: DateTime(2026, 1, 1),
      end: DateTime(2026, 12, 31),
    ));
  });

  test('unknown periods have no range', () {
    expect(budgetPeriodRange('hourly', date), isNull);
  });

  test('monthly with start day 5 runs from the 5th to the 4th', () {
    expect(
      budgetPeriodRange('monthly', DateTime(2026, 1, 10), monthStartDay: 5),
      (start: DateTime(2026, 1, 5), end: DateTime(2026, 2, 4)),
    );
    expect(
      budgetPeriodRange('monthly', DateTime(2026, 1, 3), monthStartDay: 5),
      (start: DateTime(2025, 12, 5), end: DateTime(2026, 1, 4)),
    );
    expect(
      budgetPeriodRange('monthly', DateTime(2026, 2, 4), monthStartDay: 5),
      (start: DateTime(2026, 1, 5), end: DateTime(2026, 2, 4)),
    );
    expect(
      budgetPeriodRange('monthly', DateTime(2026, 2, 5), monthStartDay: 5),
      (start: DateTime(2026, 2, 5), end: DateTime(2026, 3, 4)),
    );
  });

  test('month start day is clamped to 1 through 28', () {
    expect(clampMonthStartDay(0), 1);
    expect(clampMonthStartDay(31), 28);
    expect(
      budgetPeriodRange('monthly', DateTime(2026, 1, 10), monthStartDay: 31),
      budgetPeriodRange('monthly', DateTime(2026, 1, 10), monthStartDay: 28),
    );
  });

  test('nextMonthCycleStart is the first start day after a date', () {
    expect(nextMonthCycleStart(DateTime(2026, 1, 31), 5), DateTime(2026, 2, 5));
    expect(nextMonthCycleStart(DateTime(2026, 2, 4), 1), DateTime(2026, 3, 1));
    expect(nextMonthCycleStart(DateTime(2026, 1, 31), 1), DateTime(2026, 2, 1));
  });

  test('daysLeft counts whole calendar days including today', () {
    expect(daysLeft(DateTime(2026, 12, 27, 22), DateTime(2026, 12, 31)), 5);
    expect(daysLeft(DateTime(2026, 12, 31, 8), DateTime(2026, 12, 31)), 1);
    expect(daysLeft(DateTime(2027), DateTime(2026, 12, 31)), 1);
    expect(nextDay(DateTime(2026, 12, 31, 8)), DateTime(2027));
  });
}
